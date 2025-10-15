output "load_balancer_ip" {
  description = "The IP address of the external load balancer"
  value = var.ip_allocation_mode == "STATIC" ? var.ip_address : (
    var.lb_type == "application" && var.lb_scope == "external" && var.https_enabled ? 
    google_compute_global_forwarding_rule.https[0].ip_address : 
    (var.lb_type == "application" && var.lb_scope == "external" && var.http_enabled ? 
     google_compute_global_forwarding_rule.http[0].ip_address : null)
  )
}

output "https_forwarding_rule_name" {
  description = "The name of the HTTPS forwarding rule"
  value = var.lb_type == "application" && var.lb_scope == "external" && var.https_enabled ? google_compute_global_forwarding_rule.https[0].name : null
}

output "http_forwarding_rule_name" {
  description = "The name of the HTTP forwarding rule"
  value = var.lb_type == "application" && var.lb_scope == "external" && var.http_enabled ? google_compute_global_forwarding_rule.http[0].name : null
}

output "backend_service_name" {
  description = "The name of the backend service"
  value = var.lb_type == "application" || var.nlb_mode == "proxy" ? google_compute_backend_service.default[0].name : null
}

output "url_map_name" {
  description = "The name of the URL map"
  value = var.lb_type == "application" ? google_compute_url_map.default[0].name : null
}

output "health_check_name" {
  description = "The name of the health check"
  value = var.lb_type == "application" || var.nlb_mode == "proxy" ? google_compute_health_check.default[0].name : null
}