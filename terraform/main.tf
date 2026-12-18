data "yandex_compute_image" "ubuntu" {
  folder_id = "standard-images"
  family    = "ubuntu-2404-lts"
}

resource "yandex_vpc_network" "network" {
  name = "tf-hw-network"
}

resource "yandex_vpc_subnet" "subnet" {
  name           = "tf-hw-subnet"
  zone           = var.zone
  network_id     = yandex_vpc_network.network.id
  v4_cidr_blocks = ["10.20.0.0/24"]
}

resource "yandex_vpc_security_group" "security_group" {
  name       = "tf-hw-sg"
  network_id = yandex_vpc_network.network.id

  ingress {
    protocol       = "TCP"
    description    = "SSH"
    port           = 22
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    protocol       = "TCP"
    description    = "code-server"
    port           = 8080
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    protocol       = "ANY"
    description    = "all outbound traffic"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_compute_instance" "vm" {
  name        = "tf-hw-vm"
  zone        = var.zone
  platform_id = "standard-v3"

  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      type     = "network-hdd"
      size     = 15
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.subnet.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.security_group.id]
  }

  scheduling_policy {
    preemptible = true
  }

  metadata = {
    ssh-keys       = "${var.ssh_user}:${file(pathexpand(var.ssh_public_key_path))}"
    enable-oslogin = "false"
  }
}
