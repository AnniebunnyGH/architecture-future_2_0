aws_region        = "eu-central-1"
availability_zone = "eu-central-1a"
project_prefix    = "future20-mvp"

# Локальный запуск через LocalStack (для прода в реальном AWS достаточно сменить на false)
use_localstack      = true
localstack_endpoint = "http://localhost:4566"

# Сетевые настройки (VPC + публичная подсеть для NAT + приватная подсеть для ВМ)
vpc_cidr            = "10.10.0.0/16"
public_subnet_cidr  = "10.10.1.0/24"
private_subnet_cidr = "10.10.10.0/24"
enable_public_ip    = false

# Минимальная ВМ (2 vCPU / 2 ГБ RAM)
vm_instance_type = "t3.small"
vm_ami_id        = "ami-785db401"

# Диски: 20 ГБ SSD под систему + 10 ГБ SSD отдельно под данные (оба с шифрованием)
boot_disk_type    = "gp3"
boot_disk_size_gb = 20
data_disk_type    = "gp3"
data_disk_size_gb = 10
