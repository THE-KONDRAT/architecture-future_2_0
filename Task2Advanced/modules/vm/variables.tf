variable "vm_name" {
  type        = string
  description = "Имя виртуальной машины"
}

variable "vm_zone" {
  type        = string
  description = "Зона доступности Yandex Cloud"
}
variable "cores_number" {
  type        = number
  description = "Количество ядер vCPU"
}

variable "ram_gb" {
  type        = number
  description = "Объём оперативной памяти в ГБ"
}

variable "image_id" {
  type        = string
  description = "ID образа загрузочного диска"
}

variable "disk" {
  type = object({
    name = string
    size = number
    type = string
  })
  description = "Параметры подключаемого диска"
}

variable "subnet_id" {
  type        = string
  description = "ID подсети"
}

variable "ssh_keys" {
  type        = string
  description = "Строка с пользователем и публичным SSH-ключом (например, ubuntu:ssh-ed25519 AAAA...)"
}