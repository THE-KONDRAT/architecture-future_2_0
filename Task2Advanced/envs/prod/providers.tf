terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.96.0"
    }
  }
  required_version = ">= 1.11.0, < 2.0.0"
}

provider "yandex" {
  zone = var.vm_zone
}