terraform {
  required_version = ">= 1.5"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~> 0.130"
    }
  }
}

# Реквизиты (cloud_id, folder_id, ключ сервисного аккаунта) берутся из переменных окружения:
# YC_CLOUD_ID, YC_FOLDER_ID, YC_SERVICE_ACCOUNT_KEY_FILE. В репозитории их нет.
provider "yandex" {
  zone = var.zone
}

# Сеть и подсеть
resource "yandex_vpc_network" "main" {
  name = "${var.name_prefix}-network"
}

# Общий NAT: сервер ходит в интернет, но снаружи недоступен
resource "yandex_vpc_gateway" "nat" {
  name = "${var.name_prefix}-nat"
  shared_egress_gateway {}
}

resource "yandex_vpc_route_table" "main" {
  name       = "${var.name_prefix}-routes"
  network_id = yandex_vpc_network.main.id

  static_route {
    destination_prefix = "0.0.0.0/0"
    gateway_id         = yandex_vpc_gateway.nat.id
  }
}

resource "yandex_vpc_subnet" "main" {
  name           = "${var.name_prefix}-subnet"
  zone           = var.zone
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = [var.subnet_cidr]
  route_table_id = yandex_vpc_route_table.main.id
}

# Вход: только SSH из подсети. Выход: всё.
resource "yandex_vpc_security_group" "main" {
  name       = "${var.name_prefix}-sg"
  network_id = yandex_vpc_network.main.id

  ingress {
    description    = "SSH только из подсети"
    protocol       = "TCP"
    port           = 22
    v4_cidr_blocks = [var.subnet_cidr]
  }

  egress {
    description    = "Исходящий трафик"
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# Диск для данных
resource "yandex_compute_disk" "data" {
  name = "${var.name_prefix}-data"
  zone = var.zone
  type = "network-hdd"
  size = var.data_disk_size_gb
}

# Актуальный образ Ubuntu 24.04
data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2404-lts"
}

# Сервер без публичного IP
resource "yandex_compute_instance" "main" {
  name        = "${var.name_prefix}-vm"
  zone        = var.zone
  platform_id = "standard-v3"

  # Разрешает провайдеру остановить сервер, чтобы изменить vCPU или память
  allow_stopping_for_update = true

  resources {
    cores         = var.vm_cores
    memory        = var.vm_memory_gb
    core_fraction = 50
  }

  scheduling_policy {
    preemptible = true
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      type     = "network-ssd"
      size     = 10
    }
  }

  secondary_disk {
    disk_id     = yandex_compute_disk.data.id
    device_name = "data"
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.main.id
    security_group_ids = [yandex_vpc_security_group.main.id]
    nat                = false
  }

  metadata = {
    ssh-keys = "ubuntu:${file(pathexpand(var.ssh_public_key_path))}"
  }
}
