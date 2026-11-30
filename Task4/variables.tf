variable "cloud_id" {
  description = "ID облака в Yandex Cloud (задаётся вручную после получения аккаунта)"
  type        = string
}

variable "folder_id" {
  description = "ID каталога (Folder) в Yandex Cloud"
  type        = string
}

variable "zone" {
  description = "Зона доступности Yandex Cloud"
  type        = string
  default     = "ru-central1-a"
}

variable "project_prefix" {
  description = "Префикс имён всех создаваемых ресурсов домена"
  type        = string
  default     = "future20-mvp"
}

# --- Сеть и NAT ---
variable "subnet_cidr" {
  description = "Адресное пространство приватной подсети (CIDR)"
  type        = string
  default     = "10.10.0.0/24"
}

variable "admin_cidr" {
  description = "Доверенная подсеть, из которой разрешён SSH-доступ к ВМ"
  type        = string
  default     = "10.10.0.0/24"
}

variable "enable_public_ip" {
  description = "Выдавать ли прямой публичный IP ВМ (false = безопасный выход только через NAT-шлюз)"
  type        = bool
  default     = false
}

# --- Виртуальная машина ---
variable "vm_platform_id" {
  description = "Платформа ВМ в Yandex Cloud (Intel Ice Lake)"
  type        = string
  default     = "standard-v3"
}

variable "vm_cores" {
  description = "Количество виртуальных ядер процессора (vCPU)"
  type        = number
  default     = 2
}

variable "vm_memory_gb" {
  description = "Объём оперативной памяти (ГБ)"
  type        = number
  default     = 2
}

variable "vm_core_fraction" {
  description = "Гарантированная доля vCPU (20% — экономно для учебного/dev стенда)"
  type        = number
  default     = 20
}

variable "vm_preemptible" {
  description = "Прерываемая ВМ (true экономит до 70% для dev/тестовых стендов)"
  type        = bool
  default     = true
}

variable "vm_image_family" {
  description = "Семейство ОС для загрузочного диска"
  type        = string
  default     = "ubuntu-2204-lts"
}

variable "vm_user" {
  description = "Имя пользователя на ВМ для SSH"
  type        = string
  default     = "ubuntu"
}

variable "ssh_public_key" {
  description = "Публичный SSH-ключ (опционально, передаётся вручную при необходимости)"
  type        = string
  default     = ""
}

# --- Диски ---
variable "boot_disk_type" {
  description = "Тип системного загрузочного диска (network-ssd для быстрой работы ОС)"
  type        = string
  default     = "network-ssd"
}

variable "boot_disk_size_gb" {
  description = "Размер системного загрузочного диска (ГБ)"
  type        = number
  default     = 20
}

variable "data_disk_type" {
  description = "Тип дополнительного диска данных (network-hdd — недорогое хранение)"
  type        = string
  default     = "network-hdd"
}

variable "data_disk_size_gb" {
  description = "Размер дополнительного диска данных (ГБ)"
  type        = number
  default     = 10
}
