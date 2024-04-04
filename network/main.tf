data "google_compute_network" "existing_vpc" {
  name    = var.vpcs
  project = var.project_id
}

resource "google_compute_network" "vpc" {
  count                   = length(data.google_compute_network.existing_vpc) > 0 ? 0 : 1
  name                    = var.vpcs
  project                 = var.project_id
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "subnet" {
  for_each = { for subnet in var.subnets : subnet.subnet_name => subnet }

  name          = each.key
  ip_cidr_range = each.value.cidr_block
  network       = length(data.google_compute_network.existing_vpc) > 0 ? data.google_compute_network.existing_vpc[0].self_link : google_compute_network.vpc[0].self_link
  dynamic "secondary_ip_range" {
    for_each = each.value.secondary_ip_ranges
    content {
      range_name    = secondary_ip_range.value.range_name
      ip_cidr_range = secondary_ip_range.value.ip_cidr_range
    }
  }
  log_config {
    aggregation_interval = "INTERVAL_10_MIN"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }
}

/******************************************
	Shared VPC
 *****************************************/

# # Shared VPC code
# resource "google_compute_shared_vpc_host_project" "host" {
#   project = var.project
# }

# resource "google_compute_shared_vpc_service_project" "service" {
#   for_each = { for vpc in var.vpcs : vpc.name => vpc if vpc.shared }

#   host_project    = google_compute_shared_vpc_host_project.host.project
#   service_project = each.value.name
# }


resource "google_compute_route" "route" {
  for_each = { for route in var.routes : route.route_name => route }

  name              = each.key
  description       = each.value.description
  dest_range        = each.value.dest_range
  network           = length(data.google_compute_network.existing_vpc) > 0 ? data.google_compute_network.existing_vpc[0].name : google_compute_network.vpc[0].name
  next_hop_ip       = length(each.value.next_hop_ip) > 0 ? each.value.next_hop_ip : null
  next_hop_instance = length(each.value.next_hop_instance) > 0 ? each.value.next_hop_instance : null
  next_hop_gateway  = each.value.next_hop_gateway == true ? true : null
  priority          = each.value.priority
}

resource "google_compute_address" "internal_ip" {
  for_each = { for ip in var.internal_ips : ip.ip_name => ip }

  name         = each.key
  address      = each.value.ip_address
  subnetwork   = google_compute_subnetwork.subnet[each.value.subnet_name].self_link
  address_type = "INTERNAL"
}

resource "google_compute_firewall" "firewall" {
  for_each = { for fw in var.firewall_rules : fw.firewall_name => fw }

  name    = each.key
  network = length(data.google_compute_network.existing_vpc) > 0 ? data.google_compute_network.existing_vpc[0].name : google_compute_network.vpc[0].name

  allow {
    protocol = each.value.allow.protocol
    ports    = each.value.allow.ports
  }

  source_ranges = each.value.source_ranges
  target_tags   = each.value.target_tags
  direction     = each.value.direction
}
