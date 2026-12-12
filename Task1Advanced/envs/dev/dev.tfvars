vm_name             = "vm-dev"
vm_zone             = "ru-central1-a"
cores_number        = 2
ram_gb              = 2
subnet_id           = "<prod-subnet-id>"
ssh_public_key_path = "C:/Users/Ko12A/.ssh/id_ed25519.pub"

disk = {
  name = "disk-dev"
  size = 10
  type = "network-hdd"
}