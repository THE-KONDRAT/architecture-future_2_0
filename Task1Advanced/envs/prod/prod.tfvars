vm_name             = "vm-prod"
vm_zone             = "ru-central1-a"
cores_number        = 8
ram_gb              = 16
subnet_id           = "<prod-subnet-id>"
ssh_public_key_path = "~/.ssh/id_rsa.pub"

disk = {
  name = "disk-prod"
  size = 100
  type = "network-ssd"
}