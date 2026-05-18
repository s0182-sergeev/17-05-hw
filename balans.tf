
# Создать целевую группу ВМ
resource "yandex_lb_target_group" "tg_group1" {
  name = "my-target-group"

  # Цикл по ВМ
  dynamic "target" {
    for_each = yandex_compute_instance.vm
    content {
      subnet_id = target.value.network_interface.0.subnet_id
      address   = target.value.network_interface.0.ip_address
    }
  }
}

resource "yandex_lb_network_load_balancer" "balancer1" {
  name = "my-network-load-balancer"
  type = "external"

  listener {
    name = "my-listener1"
    port = 80
    external_address_spec {
      ip_version = "ipv4"
    }
  }

  attached_target_group {
    target_group_id = yandex_lb_target_group.tg_group1.id

    healthcheck {
      name                = "http"
      interval            = 2
      timeout             = 1
      unhealthy_threshold = 2
      healthy_threshold   = 2
      http_options {
        port = 80
        path = "/"
      }
    }
  }
}
