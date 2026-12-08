data "yandex_compute_image" "os_image" {
  family = var.image_family
}

module "vm" {
  source = "../../modules/vm"

  vm_name      = var.vm_name
  vm_zone      = var.vm_zone
  cores_number = var.cores_number
  ram_gb       = var.ram_gb
  image_id     = data.yandex_compute_image.os_image.id
  disk         = var.disk
  subnet_id    = var.subnet_id
  ssh_keys     = "ubuntu:${file(pathexpand(var.ssh_public_key_path))}"
}

output "vm_id" {
  value = module.vm.vm_id
}

output "vm_name" {
  value = module.vm.vm_name
}

output "internal_ip_address" {
  value = module.vm.internal_ip_address
}

output "external_ip_address" {
  value = module.vm.external_ip_address
}

output "secondary_disk_id" {
  value = module.vm.secondary_disk_id
}