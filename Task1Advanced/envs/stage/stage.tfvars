vm_name             = "vm-stage"
vm_zone             = "ru-central1-a"
cores_number        = 4
ram_gb              = 8
subnet_id           = "<stage-subnet-id>"
ssh_public_key_path = "~/.ssh/id_rsa.pub"

disk = {
  name = "disk-stage"
  size = 30
  type = "network-ssd"
}