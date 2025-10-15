
variable "project_id" {}
variable "region" {}
variable "lb_name" {}
variable "backend_group" {}
variable "network_self_link" {}
variable "subnetwork_self_link" {}
variable "ip_allocation_mode" {
  default = "DYNAMIC"
}
variable "ip_address" {
  default = null
}
variable "lb_scope" {}
variable "lb_type" {}
variable "http_enabled" {
  default = false
}
variable "https_enabled" {
  default = false
}
variable "certificate_self_link" {
  default = null
}
variable "health_check_port" {
  default = null
}
variable "health_check_path" {
  default = null
}
variable "backend_protocol" {
  default = "HTTP"
}
variable "nlb_mode" {
  default = null
}
variable "tcp_enabled" {
  default = false
}
variable "udp_enabled" {
  default = false
}
variable "tcp_port_range" {
  default = null
}
variable "ssl_enabled" {
  default = false
}
variable "ssl_port_range" {
  default = null
}
variable "udp_port_range" {
  default = null
}
variable "create_instance_group" {
  type = bool
  default = false
}

# Health Check
resource "google_compute_health_check" "default" {
  count = var.lb_type == "application" || var.nlb_mode == "proxy" ? 1 : 0
  name  = "${var.lb_name}-hc"
  project = var.project_id
  http_health_check {
    port         = var.health_check_port
    request_path = var.health_check_path
    proxy_header = "NONE"
  }
  check_interval_sec  = 5
  timeout_sec         = 5
  healthy_threshold   = 2
  unhealthy_threshold = 2
}

# Backend Service (for application and proxy network LB)
resource "google_compute_backend_service" "default" {
  count = var.lb_type == "application" || var.nlb_mode == "proxy" ? 1 : 0
  name                  = "${var.lb_name}-bs"
  project               = var.project_id
  protocol              = var.backend_protocol
  port_name             = lower(var.backend_protocol)
  timeout_sec           = 10
  connection_draining_timeout_sec = 300
  load_balancing_scheme = var.lb_scope == "internal" ? "INTERNAL_MANAGED" : "EXTERNAL"
  health_checks         = [google_compute_health_check.default[0].self_link]
  backend {
    group = var.backend_group
    balancing_mode = "UTILIZATION"
    capacity_scaler = 1
  }
}

# URL Map and Proxies (for application LB)
resource "google_compute_url_map" "default" {
  count = var.lb_type == "application" ? 1 : 0
  name    = "${var.lb_name}-urlmap"
  project = var.project_id
  default_service = google_compute_backend_service.default[0].self_link
}

resource "google_compute_target_http_proxy" "default" {
  count = var.lb_type == "application" && var.http_enabled ? 1 : 0
  name    = "${var.lb_name}-http-proxy"
  project = var.project_id
  url_map = google_compute_url_map.default[0].self_link
}

resource "google_compute_target_https_proxy" "default" {
  count = var.lb_type == "application" && var.https_enabled ? 1 : 0
  name             = "${var.lb_name}-https-proxy"
  project          = var.project_id
  url_map          = google_compute_url_map.default[0].self_link
  ssl_certificates = [var.certificate_self_link]
}

# Forwarding Rules for Application LB
resource "google_compute_global_forwarding_rule" "http" {
  count = var.lb_type == "application" && var.lb_scope == "external" && var.http_enabled ? 1 : 0
  name        = "${var.lb_name}-http-fr"
  project     = var.project_id
  ip_protocol = "TCP"
  port_range  = "80"
  target      = google_compute_target_http_proxy.default[0].self_link
  ip_address  = var.ip_allocation_mode == "STATIC" ? var.ip_address : null
}

resource "google_compute_global_forwarding_rule" "https" {
  count = var.lb_type == "application" && var.lb_scope == "external" && var.http_enabled ? 1 : 0
  name        = "${var.lb_name}-https-fr"
  project     = var.project_id
  ip_protocol = "TCP"
  port_range  = "443"
  target      = google_compute_target_https_proxy.default[0].self_link
  ip_address  = var.ip_allocation_mode == "STATIC" ? var.ip_address : null
}

# Proxy Network LB
resource "google_compute_target_tcp_proxy" "default" {
  count = var.lb_type == "network" && var.nlb_mode == "proxy" && var.tcp_enabled ? 1 : 0
  name    = "${var.lb_name}-tcp-proxy"
  project = var.project_id
  backend_service = google_compute_backend_service.default[0].self_link
}

resource "google_compute_target_ssl_proxy" "default" {
  count = var.lb_type == "network" && var.nlb_mode == "proxy" && var.ssl_enabled ? 1 : 0
  name    = "${var.lb_name}-ssl-proxy"
  project = var.project_id
  backend_service = google_compute_backend_service.default[0].self_link
  ssl_certificates = [var.certificate_self_link]
}

resource "google_compute_global_forwarding_rule" "tcp_proxy" {
  count = var.lb_type == "network" && var.nlb_mode == "proxy" && var.tcp_enabled ? 1 : 0
  name        = "${var.lb_name}-tcp-fr"
  project     = var.project_id
  ip_protocol = "TCP"
  port_range  = var.tcp_port_range
  target      = google_compute_target_tcp_proxy.default[0].self_link
  ip_address  = var.ip_allocation_mode == "STATIC" ? var.ip_address : null
}

resource "google_compute_global_forwarding_rule" "ssl_proxy" {
  count = var.lb_type == "network" && var.nlb_mode == "proxy" && var.ssl_enabled ? 1 : 0
  name        = "${var.lb_name}-ssl-fr"
  project     = var.project_id
  ip_protocol = "TCP"
  port_range  = var.ssl_port_range
  target      = google_compute_target_ssl_proxy.default[0].self_link
  ip_address  = var.ip_allocation_mode == "STATIC" ? var.ip_address : null
}

# Passthrough Network LB
resource "google_compute_forwarding_rule" "tcp_internal" {
  count = var.lb_type == "network" && var.lb_scope == "internal" && var.tcp_enabled && var.nlb_mode != "proxy" ? 1 : 0
  name        = "${var.lb_name}-tcp-int-fr"
  project     = var.project_id
  region      = var.region
  ip_protocol = "TCP"
  port_range  = var.tcp_port_range
  load_balancing_scheme = "INTERNAL"
  network     = var.network_self_link
  subnetwork  = var.subnetwork_self_link
  ip_address  = var.ip_allocation_mode == "STATIC" ? var.ip_address : null
  backend_service = var.lb_type == "network" && var.nlb_mode != "proxy" ? null : null
  #target      = var.backend_group
}

resource "google_compute_forwarding_rule" "udp_internal" {
  count = var.lb_type == "network" && var.lb_scope == "internal" && var.udp_enabled && var.nlb_mode != "proxy" ? 1 : 0
  name        = "${var.lb_name}-udp-int-fr"
  project     = var.project_id
  region      = var.region
  ip_protocol = "UDP"
  port_range  = var.udp_port_range
  load_balancing_scheme = "INTERNAL"
  network     = var.network_self_link
  subnetwork  = var.subnetwork_self_link
  ip_address  = var.ip_allocation_mode == "STATIC" ? var.ip_address : null
  backend_service = var.lb_type == "network" && var.nlb_mode != "proxy" ? null : null
  #target      = var.backend_group
}

resource "google_compute_forwarding_rule" "http_internal" {
  count = var.lb_type == "application" && var.lb_scope == "internal" && var.http_enabled ? 1 : 0
  name        = "${var.lb_name}-http-int-fr"
  project     = var.project_id
  region      = var.region
  ip_protocol = "TCP"
  port_range  = "80"
  load_balancing_scheme = "INTERNAL_MANAGED"
  network     = var.network_self_link
  subnetwork  = var.subnetwork_self_link
  ip_address  = var.ip_allocation_mode == "STATIC" ? var.ip_address : null
  backend_service = google_compute_backend_service.default[0].self_link
}

resource "google_compute_global_forwarding_rule" "http" {
  count = var.lb_type == "application" && var.lb_scope == "external" && var.http_enabled ? 1 : 0
  name        = "${var.lb_name}-http-fr"
  project     = var.project_id
  ip_protocol = "TCP"
  port_range  = "80"
  target      = google_compute_target_http_proxy.default[0].self_link
  ip_address  = var.ip_allocation_mode == "STATIC" ? var.ip_address : null
}
