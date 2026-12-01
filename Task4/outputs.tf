output "vpc_id" {
  description = "ID созданной облачной сети (VPC)"
  value       = aws_vpc.main.id
}

output "public_subnet_id" {
  description = "ID публичной подсети (для NAT-шлюза)"
  value       = aws_subnet.public_subnet.id
}

output "private_subnet_id" {
  description = "ID приватной подсети (для ВМ)"
  value       = aws_subnet.private_subnet.id
}

output "nat_gateway_id" {
  description = "ID NAT-шлюза"
  value       = aws_nat_gateway.nat.id
}

output "nat_public_ip" {
  description = "Внешний Elastic IP, через который ВМ выходит в интернет"
  value       = aws_eip.nat_eip.public_ip
}

output "security_group_id" {
  description = "ID группы безопасности (Firewall)"
  value       = aws_security_group.vm_sg.id
}

output "vm_id" {
  description = "ID созданной виртуальной машины (EC2)"
  value       = aws_instance.app_vm.id
}

output "vm_private_ip" {
  description = "Внутренний (приватный) IP-адрес виртуальной машины"
  value       = aws_instance.app_vm.private_ip
}

output "data_disk_id" {
  description = "ID отдельного диска данных (EBS)"
  value       = aws_ebs_volume.data_disk.id
}
