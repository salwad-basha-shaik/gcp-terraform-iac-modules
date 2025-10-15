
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
variable "load_balancing_scheme" {
  default = "EXTERNAL"
}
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
  type    = bool
  default = false
}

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

resource "google_compute_backend_service" "default" {
  count = var.lb_type == "application" || var.nlb_mode == "proxy" ? 1 : 0
  name                  = "${var.lb_name}-bs"
  project               = var.project_id
  protocol              = var.backend_protocol
  port_name             = lower(var.backend_protocol)
  timeout_sec           = 10
  connection_draining_timeout_sec = 300
  load_balancing_scheme = var.load_balancing_scheme
  health_checks         = length(google_compute_health_check.default) > 0 ? [google_compute_health_check.default[0].self_link] : []
  backend {
    group           = var.backend_group
    balancing_mode  = "UTILIZATION"
    capacity_scaler = 1
  }
}

resource "google_compute_url_map" "default" {
  count = var.lb_type == "application" ? 1 : 0
  name    = "${var.lb_name}-urlmap"
  project = var.project_id
  default_service = google_compute_backend_service.default[0].self_link
}

resource "google_compute_target_http_proxy" "default" {
  count = var.lb_type == "application" && var.lb_scope == "external" && var.http_enabled ? 1 : 0
  name    = "${var.lb_name}-http-proxy"
  project = var.project_id
  url_map = google_compute_url_map.default[0].self_link
}

resource "google_compute_target_https_proxy" "default" {
  count = var.lb_type == "application" && var.lb_scope == "external" && var.https_enabled ? 1 : 0
  name             = "${var.lb_name}-https-proxy"
  project          = var.project_id
  url_map          = google_compute_url_map.default[0].self_link
  ssl_certificates = [var.certificate_self_link]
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

resource "google_compute_global_forwarding_rule" "https" {
  count = var.lb_type == "application" && var.lb_scope == "external" && var.https_enabled ? 1 : 0
  name        = "${var.lb_name}-https-fr"
  project     = var.project_id
  ip_protocol = "TCP"
  port_range  = "443"
  target      = google_compute_target_https_proxy.default[0].self_link
  ip_address  = var.ip_allocation_mode == "STATIC" ? var.ip_address : null
}

resource "google_compute_forwarding_rule" "http_internal" {
  count = var.lb_type == "application" && var.lb_scope == "internal" && var.http_enabled ? 1 : 0
  name        = "${var.lb_name}-http-int-fr"
  project     = var.project_id
  region      = var.region
  ip_protocol = "TCP"
  port_range  = "80"
  load_balancing_scheme = var.load_balancing_scheme
  network     = var.network_self_link
  subnetwork  = var.subnetwork_self_link
  ip_address  = var.ip_allocation_mode == "STATIC" ? var.ip_address : null
  backend_service = google_compute_backend_service.default[0].self_link
}

resource "google_compute_forwarding_rule" "https_internal" {
  count = var.lb_type == "application" && var.lb_scope == "internal" && var.https_enabled ? 1 : 0
  name        = "${var.lb_name}-https-int-fr"
  project     = var.project_id
  region      = var.region
  ip_protocol = "TCP"
  port_range  = "443"
  load_balancing_scheme = var.load_balancing_scheme
  network     = var.network_self_link
  subnetwork  = var.subnetwork_self_link
  ip_address  = var.ip_allocation_mode == "STATIC" ? var.ip_address : null
  backend_service = google_compute_backend_service.default[0].self_link
}
