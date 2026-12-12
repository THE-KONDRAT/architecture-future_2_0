variable "vm_name" {
  type = string
}

variable "vm_zone" {
  type = string
}

variable "cores_number" {
  type = number
}

variable "ram_gb" {
  type = number
}

variable "image_family" {
  type    = string
  default = "ubuntu-2204-lts"
}

variable "disk" {
  type = object({
    name = string
    size = number
    type = string
  })
}

variable "subnet_id" {
  type = string
}

variable "ssh_public_key" {
  type        = string
  description = "TF_VAR_ssh_public_key в CI/CD"
}