output "network_self_links" {
  value = {
    for vpc in var.vpcs : vpc => google_compute_network.vpc[vpc].self_link
  }
}

output "route_names" {
  value = [for route in var.routes : route.route_name]
}

output "internal_ip_addresses" {
  value = {
    for ip in var.internal_ips : ip.ip_name => google_compute_address.internal_ip[ip.ip_name].address
  }
}

output "firewall_rule_names" {
  value = [for fw in var.firewall_rules : fw.firewall_name]
}
