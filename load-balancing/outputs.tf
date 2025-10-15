output "http_forwarding_rule_internal" {
  value       = try(google_compute_forwarding_rule.http_internal[0].self_link, null)
  description = "Internal HTTP forwarding rule link"
}

output "http_forwarding_rule_external" {
  value       = try(google_compute_global_forwarding_rule.http[0].self_link, null)
  description = "External HTTP forwarding rule link"
}

output "https_forwarding_rule_internal" {
  value       = try(google_compute_forwarding_rule.https_internal[0].self_link, null)
  description = "Internal HTTPS forwarding rule link"
}

output "https_forwarding_rule_external" {
  value       = try(google_compute_global_forwarding_rule.https[0].self_link, null)
  description = "External HTTPS forwarding rule link"
}

output "tcp_proxy_forwarding_rule" {
  value       = try(google_compute_global_forwarding_rule.tcp_proxy[0].self_link, null)
  description = "TCP proxy forwarding rule link"
}

output "ssl_proxy_forwarding_rule" {
  value       = try(google_compute_global_forwarding_rule.ssl_proxy[0].self_link, null)
  description = "SSL proxy forwarding rule link"
}

output "tcp_internal_forwarding_rule" {
  value       = try(google_compute_forwarding_rule.tcp_internal[0].self_link, null)
  description = "Internal TCP forwarding rule link"
}

output "udp_internal_forwarding_rule" {
  value       = try(google_compute_forwarding_rule.udp_internal[0].self_link, null)
  description = "Internal UDP forwarding rule link"
}

