
module "alb_external_global" {
  source     = "./modules/alb"
  count      = var.alb.enable_alb ? 1 : 0
  project_id = var.project_id

  name                   = var.alb.name
  ip_address_name        = var.alb.ip_address_name
  http_to_https_redirect = var.alb.http_to_https_redirect

  ssl_certificate_path     = var.alb.ssl_certificate_path

  backend_groups            = var.alb.backend_groups
  backend_port              = var.alb.backend_port
  health_check_request_path = var.alb.health_check_request_path
}

module "nlb_regional" {
  source = "./modules/nlb"
  count  = var.nlb.enable_nlb ? 1 : 0

  project_id = var.project_id
  region     = var.nlb.region
  name       = var.nlb.name
  scheme     = var.nlb.scheme

  shared_vpc_network_self_link    = try(var.nlb.shared_vpc_network_self_link, null)
  shared_vpc_subnetwork_self_link = try(var.nlb.shared_vpc_subnetwork_self_link, null)

  hc_protocol = var.nlb.hc_protocol
  hc_port     = var.nlb.hc_port

  backend_groups   = var.nlb.backend_groups
  forwarding_rules = var.nlb.forwarding_rules
}
