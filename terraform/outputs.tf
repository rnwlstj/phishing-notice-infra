output "dku_zone_name" {
  value = data.cloudstack_zone.dku.name
}

output "web_ips" {
  value = cloudstack_instance.test[*].ip_address
}

output "lb_ip" {
  value = cloudstack_instance.lb.ip_address
}
