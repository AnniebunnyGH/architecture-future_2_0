output "vpc_network_id" {
  description = "ID созданной облачной сети (VPC)"
  value       = yandex_vpc_network.main.id
}

output "private_subnet_id" {
  description = "ID приватной подсети"
  value       = yandex_vpc_subnet.private_subnet.id
}

output "nat_gateway_id" {
  description = "ID NAT-шлюза для исходящего доступа в интернет"
  value       = yandex_vpc_gateway.nat_gateway.id
}

output "security_group_id" {
  description = "ID группы безопасности (firewall)"
  value       = yandex_vpc_security_group.vm_sg.id
}

output "boot_disk_id" {
  description = "ID системного SSD-диска"
  value       = yandex_compute_disk.boot_disk.id
}

output "data_disk_id" {
  description = "ID дополнительного диска данных"
  value       = yandex_compute_disk.data_disk.id
}

output "vm_id" {
  description = "ID виртуальной машины"
  value       = yandex_compute_instance.app_vm.id
}

output "vm_name" {
  description = "Имя виртуальной машины"
  value       = yandex_compute_instance.app_vm.name
}

output "vm_private_ip" {
  description = "Внутренний (приватный) IP-адрес ВМ в подсети"
  value       = yandex_compute_instance.app_vm.network_interface[0].ip_address
}
