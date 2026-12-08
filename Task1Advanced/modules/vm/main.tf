terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.96.0"
    }
  }
}

resource "yandex_compute_disk" "secondary_disk" {
  name = var.disk.name
  size = var.disk.size
  type = var.disk.type
  zone = var.vm_zone
}

resource "yandex_compute_instance" "vm" {
  name        = var.vm_name
  zone        = var.vm_zone
  platform_id = "standard-v3"


  resources {
    cores  = var.cores_number
    memory = var.ram_gb
  }

  boot_disk {
    initialize_params {
      image_id = var.image_id
    }
  }

  secondary_disk {
    disk_id = yandex_compute_disk.secondary_disk.id
  }

  network_interface {
    subnet_id = var.subnet_id
    nat       = true
  }

  metadata = {
    ssh-keys = var.ssh_keys
  }
}