# Только значения без секретов. cloud_id, folder_id и ключ передаются через переменные окружения.
name_prefix         = "data-platform"
zone                = "ru-central1-a"
subnet_cidr         = "10.10.0.0/24"
vm_cores            = 2
vm_memory_gb        = 4
data_disk_size_gb   = 20
ssh_public_key_path = "~/.ssh/id_ed25519.pub"
