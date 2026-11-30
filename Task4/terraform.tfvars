# Замените значения ниже на реальные ID из вашей консоли Yandex Cloud перед запуском apply.
# Секретный токен доступа (YC_TOKEN) сюда НЕ пишем — он передаётся через переменную окружения.
cloud_id  = "b1g00000000000000000"
folder_id = "b1g00000000000000000"
zone      = "ru-central1-a"

project_prefix = "future20-mvp"

# Сетевые настройки (приватная подсеть + выход через NAT без белого IP)
subnet_cidr      = "10.110.0.0/24"
admin_cidr       = "10.10.0.0/24"
enable_public_ip = false

# Минимальная ВМ для учебного/MVP стенда (дёшево и достаточно для проверки)
vm_platform_id   = "standard-v3"
vm_cores         = 2
vm_memory_gb     = 2
vm_core_fraction = 20
vm_preemptible   = true

# Диски: 20 ГБ SSD под систему + 10 ГБ HDD отдельно под данные
boot_disk_type    = "network-ssd"
boot_disk_size_gb = 20
data_disk_type    = "network-hdd"
data_disk_size_gb = 10
