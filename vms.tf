// использовать самый свежий образ ubuntu
data "yandex_compute_image" "ubuntu_2204_lts" {
  family = "ubuntu-2204-lts"
}

// для настройки ВМ
locals {
  vms_config = {
    "vm-0" = {
      zone      = yandex_vpc_subnet.snet["subnet-a"].zone // "ru-central1-a"
      subnet_id = yandex_vpc_subnet.snet["subnet-a"].id
    }
    "vm-1" = {
      zone      = yandex_vpc_subnet.snet["subnet-b"].zone // "ru-central1-b"
      subnet_id = yandex_vpc_subnet.snet["subnet-b"].id
    }
  }
}

// создать ВМ
resource "yandex_compute_instance" "vm" {
  for_each = local.vms_config // аргумент count не использовал, т.к. ввел структуру для описания настройки ВМ

  name     = each.key        // имя ВМ в облачной консоли
  hostname = each.key        // формирует FQDN имя хоста, без hostname будет сгенерировано случайное имя
  zone     = each.value.zone // зона ВМ должна совпадать с зоной subnet!

  platform_id = "standard-v3"

  resources {
    cores         = 2
    memory        = 1
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu_2204_lts.image_id
      type     = "network-hdd"
      size     = 10
    }
  }

  metadata = {
    serial-port-enable = 1
    ssh-keys           = "ubuntu:${file("~/.ssh/id_ed30032026.pub")}"
  }

  // прерываемая ВМ
  scheduling_policy { preemptible = true }

  network_interface {
    subnet_id          = each.value.subnet_id // зона ВМ должна совпадать с зоной subnet!
    nat                = true
    security_group_ids = [yandex_vpc_security_group.LAN.id, yandex_vpc_security_group.redundancy.id]
  }
}
