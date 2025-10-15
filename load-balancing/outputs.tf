
output "http_forwarding_rule" {
  value       = try([for fr in google_compute_global_forwarding_rule.http : fr.self_link], [])
  description = "HTTP forwarding rule links"
}

output "https_forwarding_rule" {
  value       = try([for fr in google_compute_global_forwarding_rule.https : fr.self_link], [])
  description = "HTTPS forwarding rule links"
}

output "http_forwarding_rule_internal" {
  value       = try(google_compute_forwarding_rule.http_internal[0].self_link, null)
  description = "Internal HTTP forwarding rule link"
}

output "http_forwarding_rule_external" {
  value       = try(google_compute_global_forwarding_rule.http[0].self_link, null)
  description = "External HTTP forwarding rule link"
}

output "tcp_proxy_forwarding_rule" {
  value       = try([for fr in google_compute_global_forwarding_rule.tcp_proxy : fr.self_link], [])
  description = "TCP proxy forwarding rule links"
}

output "ssl_proxy_forwarding_rule" {
  value       = try([for fr in google_compute_global_forwarding_rule.ssl_proxy : fr.self_link], [])
  description = "SSL proxy forwarding rule links"
}

output "tcp_internal_forwarding_rule" {
  value       = try([for fr in google_compute_forwarding_rule.tcp_internal : fr.self_link], [])
  description = "Internal TCP forwarding rule links"
}

output "udp_internal_forwarding_rule" {
  value       = try([for fr in google_compute_forwarding_rule.udp_internal : fr.self_link], [])
  description = "Internal UDP forwarding rule links"
}
