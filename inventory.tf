
// создать файл hosts.ini на управляющем хосте в текущем каталоге
resource "local_file" "inventory" {
  content  = <<-XYZ
    [webservers]
    ${yandex_compute_instance.vm["vm-0"].network_interface.0.nat_ip_address}
    # подключение ssh ubuntu@${yandex_compute_instance.vm["vm-0"].network_interface.0.nat_ip_address}
    # адрес во внутренней сети ${yandex_compute_instance.vm["vm-0"].network_interface.0.ip_address}

    ${yandex_compute_instance.vm["vm-1"].network_interface.0.nat_ip_address}
    # подключение ssh ubuntu@${yandex_compute_instance.vm["vm-1"].network_interface.0.nat_ip_address}
    # адрес во внутренней сети ${yandex_compute_instance.vm["vm-1"].network_interface.0.ip_address}
    XYZ
  filename = "./hosts.ini"
}
