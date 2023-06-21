
output "subnetwork_self_links" {
  value = {
    for subnet in var.subnets : subnet.subnet_name => google_compute_subnetwork.subnet[subnet.subnet_name].self_link
  }
}
