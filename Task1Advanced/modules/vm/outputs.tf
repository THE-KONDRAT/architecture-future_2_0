output "vm_id" {
  description = "Идентификатор ВМ"
  value       = yandex_compute_instance.vm.id
}

output "vm_name" {
  description = "Имя ВМ"
  value       = yandex_compute_instance.vm.name
}

output "internal_ip_address" {
  description = "Внутренний IPv4-адрес ВМ"
  value       = yandex_compute_instance.vm.network_interface.0.ip_address
}

output "external_ip_address" {
  description = "Публичный IPv4-адрес ВМ"
  value       = yandex_compute_instance.vm.network_interface.0.nat_ip_address
}

output "secondary_disk_id" {
  description = "Идентификатор подключаемого диска"
  value       = yandex_compute_disk.secondary_disk.id
}