vm_name             = "vm-dev"
vm_zone             = "ru-central1-a"
cores_number        = 2
ram_gb              = 2
subnet_id           = "<dev-subnet-id>
ssh_public_key_path = "~/.ssh/id_rsa.pub"

disk = {
  name = "disk-dev"
  size = 10
  type = "network-hdd"
}