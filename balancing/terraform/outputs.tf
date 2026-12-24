output "nginx_public_ip" {
  value = yandex_compute_instance.nginx.network_interface[0].nat_ip_address
}

output "nat_public_ip" {
  value = yandex_compute_instance.nat.network_interface[0].nat_ip_address
}

output "backend_private_ips" {
  value = yandex_compute_instance.backend[*].network_interface[0].ip_address
}

output "backend_1_private_ip" {
  value = yandex_compute_instance.backend[0].network_interface[0].ip_address
}

output "backend_2_private_ip" {
  value = yandex_compute_instance.backend[1].network_interface[0].ip_address
}

output "clickhouse_private_ip" {
  value = yandex_compute_instance.clickhouse.network_interface[0].ip_address
}
