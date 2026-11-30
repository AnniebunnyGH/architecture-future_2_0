terraform {
  required_version = ">= 1.5.0"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.120.0"
    }
  }
}

# Провайдер Yandex Cloud.
# Токен доступа передаётся безопасно через переменную окружения YC_TOKEN
# (или YC_SERVICE_ACCOUNT_KEY_FILE) — секреты не хранятся в Git.
provider "yandex" {
  cloud_id  = var.cloud_id
  folder_id = var.folder_id
  zone      = var.zone
}

# ==================== 1. СЕТЕВАЯ ИНФРАСТРУКТУРА (VPC + NAT) ====================

# Изолированная облачная сеть (VPC) для тестового/MVP контура домена
resource "yandex_vpc_network" "main" {
  name        = "${var.project_prefix}-vpc"
  description = "Изолированная VPC-сеть для доменного стенда «Будущее 2.0»"
}

# NAT-шлюз: даёт приватным ВМ выход в интернет (за обновлениями),
# но закрывает прямой входящий доступ из интернета
resource "yandex_vpc_gateway" "nat_gateway" {
  name = "${var.project_prefix}-nat-gateway"

  shared_egress_gateway {}
}

# Таблица маршрутизации: весь исходящий трафик (0.0.0.0/0) направляется через NAT-шлюз
resource "yandex_vpc_route_table" "nat_route_table" {
  name       = "${var.project_prefix}-nat-rt"
  network_id = yandex_vpc_network.main.id

  static_route {
    destination_prefix = "0.0.0.0/0"
    gateway_id         = yandex_vpc_gateway.nat_gateway.id
  }
}

# Приватная подсеть, подключённая к таблице маршрутизации с NAT
resource "yandex_vpc_subnet" "private_subnet" {
  name           = "${var.project_prefix}-private-subnet"
  zone           = var.zone
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = [var.subnet_cidr]
  route_table_id = yandex_vpc_route_table.nat_route_table.id
}

# Группа безопасности (Firewall): минимально необходимые правила доступа
resource "yandex_vpc_security_group" "vm_sg" {
  name        = "${var.project_prefix}-vm-sg"
  description = "Базовые правила фильтрации трафика для ВМ домена"
  network_id  = yandex_vpc_network.main.id

  # Входящий SSH только из внутренней подсети / доверенной админ-сети
  ingress {
    description    = "SSH доступ из доверенной сети"
    protocol       = "TCP"
    port           = 22
    v4_cidr_blocks = [var.admin_cidr]
  }

  # Внутренний HTTP/HTTPS трафик внутри подсети
  ingress {
    description    = "Внутренний HTTPS внутри подсети"
    protocol       = "TCP"
    port           = 443
    v4_cidr_blocks = [var.subnet_cidr]
  }

  # Исходящий трафик наружу (обновления ОС и пакетов через NAT-шлюз)
  egress {
    description    = "Исходящий трафик через NAT"
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# ==================== 2. ОБРАЗ И ДИСКИ (DISK) ====================

# Актуальный образ Ubuntu 22.04 LTS из официального каталога Yandex Cloud
data "yandex_compute_image" "ubuntu" {
  family = var.vm_image_family
}

# Системный загрузочный SSD-диск
resource "yandex_compute_disk" "boot_disk" {
  name     = "${var.project_prefix}-boot-disk"
  type     = var.boot_disk_type
  zone     = var.zone
  size     = var.boot_disk_size_gb
  image_id = data.yandex_compute_image.ubuntu.id
}

# Отдельный диск данных (отделяем данные от ОС для безопасного пересоздания ВМ)
resource "yandex_compute_disk" "data_disk" {
  name = "${var.project_prefix}-data-disk"
  type = var.data_disk_type
  zone = var.zone
  size = var.data_disk_size_gb
}

# ==================== 3. ВИРТУАЛЬНАЯ МАШИНА (VM) ====================

resource "yandex_compute_instance" "app_vm" {
  name        = "${var.project_prefix}-app-vm"
  description = "Минимальная ВМ доменного стенда «Будущее 2.0»"
  platform_id = var.vm_platform_id
  zone        = var.zone

  resources {
    cores         = var.vm_cores
    memory        = var.vm_memory_gb
    core_fraction = var.vm_core_fraction
  }

  boot_disk {
    disk_id = yandex_compute_disk.boot_disk.id
  }

  secondary_disk {
    disk_id     = yandex_compute_disk.data_disk.id
    auto_delete = false
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.private_subnet.id
    nat                = var.enable_public_ip
    security_group_ids = [yandex_vpc_security_group.vm_sg.id]
  }

  # Опциональный SSH-ключ, если передан в переменной
  metadata = var.ssh_public_key != "" ? {
    ssh-keys = "${var.vm_user}:${var.ssh_public_key}"
  } : {}

  scheduling_policy {
    preemptible = var.vm_preemptible
  }
}
