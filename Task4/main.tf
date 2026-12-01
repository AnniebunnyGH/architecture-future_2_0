terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.80"
    }
  }
}

# Провайдер AWS.
# При use_localstack = true перенаправляет API-вызовы в локальный облачный эмулятор (LocalStack),
# а при use_localstack = false разворачивает эту же инфраструктуру в реальном AWS.
provider "aws" {
  region                      = var.aws_region
  access_key                  = var.use_localstack ? "test" : null
  secret_key                  = var.use_localstack ? "test" : null
  skip_credentials_validation = var.use_localstack
  skip_metadata_api_check     = var.use_localstack
  skip_requesting_account_id  = var.use_localstack

  dynamic "endpoints" {
    for_each = var.use_localstack ? [1] : []
    content {
      ec2 = var.localstack_endpoint
      sts = var.localstack_endpoint
    }
  }
}

# ==================== 1. СЕТЕВАЯ ИНФРАСТРУКТУРА (VPC + SUBNETS + NAT) ====================

# Изолированная облачная сеть (VPC) для доменного стенда «Будущее 2.0»
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name    = "${var.project_prefix}-vpc"
    Project = "Future-2.0"
  }
}

# Интернет-шлюз (IGW) — точка выхода во внешний мир для NAT-шлюза
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_prefix}-igw"
  }
}

# Публичная подсеть — здесь размещается только NAT-шлюз (сами ВМ сюда не ставим)
resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_prefix}-public-subnet"
    Tier = "public"
  }
}

# Приватная подсеть — здесь размещается ВМ домена (прямой доступ из интернета закрыт)
resource "aws_subnet" "private_subnet" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.private_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_prefix}-private-subnet"
    Tier = "private"
  }
}

# Внешний статический IP (Elastic IP) для NAT-шлюза
resource "aws_eip" "nat_eip" {
  domain = "vpc"

  tags = {
    Name = "${var.project_prefix}-nat-eip"
  }
}

# NAT-шлюз: даёт ВМ в приватной подсети односторонний выход в интернет (за обновлениями),
# блокируя входящие подключения извне
resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public_subnet.id
  depends_on    = [aws_internet_gateway.igw]

  tags = {
    Name = "${var.project_prefix}-nat-gw"
  }
}

# Таблица маршрутизации для приватной подсети: весь исходящий трафик (0.0.0.0/0) -> NAT-шлюз
resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }

  tags = {
    Name = "${var.project_prefix}-private-rt"
  }
}

# Привязка таблицы маршрутизации с NAT к приватной подсети
resource "aws_route_table_association" "private_rta" {
  subnet_id      = aws_subnet.private_subnet.id
  route_table_id = aws_route_table.private_rt.id
}

# Группа безопасности (Firewall): минимально необходимые правила доступа
resource "aws_security_group" "vm_sg" {
  name        = "${var.project_prefix}-vm-sg"
  description = "Base firewall rules for Future 2.0 domain VM"
  vpc_id      = aws_vpc.main.id

  # SSH только из внутренней доверенной сети VPC
  ingress {
    description = "SSH access from trusted internal VPC"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  # HTTPS только внутри сети VPC
  ingress {
    description = "Internal HTTPS traffic inside VPC"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  # Исходящий трафик наружу (обновления ОС и пакетов через NAT-шлюз)
  egress {
    description = "Outbound traffic via NAT Gateway"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_prefix}-vm-sg"
  }
}

# ==================== 2. ВИРТУАЛЬНАЯ МАШИНА (VM) И ДИСКИ (DISK) ====================

# Минимальная ВМ доменного стенда (2 vCPU / 2 ГБ RAM, загрузочный SSD 20 ГБ, без белого IP)
resource "aws_instance" "app_vm" {
  ami                         = var.vm_ami_id
  instance_type               = var.vm_instance_type
  subnet_id                   = aws_subnet.private_subnet.id
  vpc_security_group_ids      = [aws_security_group.vm_sg.id]
  associate_public_ip_address = var.enable_public_ip

  root_block_device {
    volume_type           = var.boot_disk_type
    volume_size           = var.boot_disk_size_gb
    encrypted             = true
    delete_on_termination = true
  }

  tags = {
    Name    = "${var.project_prefix}-app-vm"
    Role    = "domain-mvp"
    Project = "Future-2.0"
  }
}

# Отдельный диск данных (EBS 10 ГБ) — отделён от ОС для сохранности данных при пересоздании ВМ
resource "aws_ebs_volume" "data_disk" {
  availability_zone = var.availability_zone
  size              = var.data_disk_size_gb
  type              = var.data_disk_type
  encrypted         = true

  tags = {
    Name = "${var.project_prefix}-data-disk"
  }
}

# Подключение диска данных к виртуальной машине
resource "aws_volume_attachment" "data_disk_attach" {
  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.data_disk.id
  instance_id = aws_instance.app_vm.id
}
