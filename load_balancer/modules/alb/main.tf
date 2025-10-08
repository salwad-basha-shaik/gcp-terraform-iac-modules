
locals {
  enable_http        = var.http_to_https_redirect
  use_cert_manager   = var.ssl_certificate_path != ""
}

resource "google_compute_global_address" "ip" {
  count = var.ip_address_name != null ? 1 : 0
  name  = var.ip_address_name
}

resource "google_compute_backend_service" "default" {
  name                  = "${var.name}-backend"
  protocol              = "HTTP"
  load_balancing_scheme = "EXTERNAL"
  port_name             = "http"
  timeout_sec           = 30
  health_checks         = [google_compute_health_check.http.id]

  dynamic "backend" {
    for_each = var.backend_groups
    content {
      group           = backend.value.group_self_link
      balancing_mode  = try(backend.value.balancing_mode, null)
      capacity_scaler = try(backend.value.capacity_scaler, null)
      max_utilization = try(backend.value.max_utilization, null)
    }
  }
}

resource "google_compute_health_check" "http" {
  name = "${var.name}-hc"
  http_health_check {
    port         = var.backend_port
    request_path = var.health_check_request_path
  }
}

resource "google_compute_url_map" "default" {
  name            = "${var.name}-urlmap"
  default_service = google_compute_backend_service.default.id
}

resource "google_compute_target_http_proxy" "http" {
  count   = local.enable_http ? 1 : 0
  name    = "${var.name}-http-proxy"
  url_map = google_compute_url_map.default.id
}

resource "google_compute_target_https_proxy" "https" {
  name    = "${var.name}-https-proxy"
  url_map = google_compute_url_map.default.id

  ssl_certificates = local.use_cert_manager ? [var.ssl_certificate_path] : []
}

resource "google_compute_global_forwarding_rule" "http" {
  count                 = local.enable_http ? 1 : 0
  name                  = "${var.name}-fw-http"
  ip_protocol           = "TCP"
  port_range            = "80"
  target                = google_compute_target_http_proxy.http[0].id
  load_balancing_scheme = "EXTERNAL"
  ip_address            = try(google_compute_global_address.ip[0].id, null)
}

resource "google_compute_global_forwarding_rule" "https" {
  name                  = "${var.name}-fw-https"
  ip_protocol           = "TCP"
  port_range            = "443"
  target                = google_compute_target_https_proxy.https.id
  load_balancing_scheme = "EXTERNAL"
  ip_address            = try(google_compute_global_address.ip[0].id, null)
}
