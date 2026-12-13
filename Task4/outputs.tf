output "network_id" {
  description = "ID сети"
  value       = yandex_vpc_network.main.id
}

output "subnet_id" {
  description = "ID подсети"
  value       = yandex_vpc_subnet.main.id
}

output "vm_id" {
  description = "ID сервера"
  value       = yandex_compute_instance.main.id
}

output "vm_internal_ip" {
  description = "Внутренний IP сервера"
  value       = yandex_compute_instance.main.network_interface[0].ip_address
}

output "data_disk_id" {
  description = "ID диска данных"
  value       = yandex_compute_disk.data.id
}
