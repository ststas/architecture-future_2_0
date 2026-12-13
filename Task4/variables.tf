variable "name_prefix" {
  description = "Префикс имён ресурсов. Для другого домена задаём другое значение"
  type        = string
}

variable "zone" {
  description = "Зона доступности"
  type        = string
}

variable "subnet_cidr" {
  description = "Адреса подсети"
  type        = string
}

variable "vm_cores" {
  description = "Число vCPU у сервера"
  type        = number
}

variable "vm_memory_gb" {
  description = "Память сервера, ГБ"
  type        = number
}

variable "data_disk_size_gb" {
  description = "Размер диска данных, ГБ"
  type        = number
}

variable "ssh_public_key_path" {
  description = "Путь к публичному SSH-ключу"
  type        = string
}
