/******************************************
	Subnet configuration
 *****************************************/
resource "google_compute_subnetwork" "subnet" {
  for_each = { for subnet in var.subnets : subnet.subnet_name => subnet }

  name          = each.key
  ip_cidr_range = each.value.cidr_block
  network       = google_compute_network.vpc[each.value.vpc_name].self_link
  dynamic "secondary_ip_range" {
    for_each = each.value.secondary_ip_ranges != null ? [each.value.secondary_ip_ranges] : []
    content {
      range_name    = secondary_ip_range.value.0.range_name
      ip_cidr_range = secondary_ip_range.value.0.ip_cidr_range
    }
  }
}