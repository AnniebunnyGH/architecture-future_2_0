variable "aws_region" {
  description = "Облачный регион AWS"
  type        = string
  default     = "eu-central-1"
}

variable "availability_zone" {
  description = "Зона доступности для подсетей, ВМ и диска"
  type        = string
  default     = "eu-central-1a"
}

variable "project_prefix" {
  description = "Префикс имён всех создаваемых ресурсов домена"
  type        = string
  default     = "future20-mvp"
}

# --- Режим локального тестирования (LocalStack) ---
variable "use_localstack" {
  description = "Запускать против локального эмулятора LocalStack (true) или реального AWS (false)"
  type        = bool
  default     = true
}

variable "localstack_endpoint" {
  description = "Адрес локального API-эндпоинта LocalStack"
  type        = string
  default     = "http://localhost:4566"
}

# --- Сеть и NAT ---
variable "vpc_cidr" {
  description = "Адресное пространство изолированной сети VPC (CIDR)"
  type        = string
  default     = "10.10.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR публичной подсети (только для NAT-шлюза)"
  type        = string
  default     = "10.10.1.0/24"
}

variable "private_subnet_cidr" {
  description = "CIDR приватной подсети (для виртуальной машины без белого IP)"
  type        = string
  default     = "10.10.10.0/24"
}

variable "enable_public_ip" {
  description = "Выдавать ли прямой публичный IP ВМ (false = безопасный выход только через NAT)"
  type        = bool
  default     = false
}

# --- Виртуальная машина ---
variable "vm_instance_type" {
  description = "Тип ВМ (t3.small = 2 vCPU / 2 ГБ RAM — минимальный учебный стенд)"
  type        = string
  default     = "t3.small"
}

variable "vm_ami_id" {
  description = "ID образа ОС Ubuntu Linux (для LocalStack/AWS)"
  type        = string
  default     = "ami-785db401"
}

# --- Диски ---
variable "boot_disk_type" {
  description = "Тип системного SSD-диска (gp3)"
  type        = string
  default     = "gp3"
}

variable "boot_disk_size_gb" {
  description = "Размер системного загрузочного диска (ГБ)"
  type        = number
  default     = 20
}

variable "data_disk_type" {
  description = "Тип дополнительного диска данных (gp3)"
  type        = string
  default     = "gp3"
}

variable "data_disk_size_gb" {
  description = "Размер дополнительного диска данных (ГБ)"
  type        = number
  default     = 10
}
