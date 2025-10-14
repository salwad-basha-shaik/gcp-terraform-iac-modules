
output "http_forwarding_rule" {
  value = google_compute_global_forwarding_rule.http[*].self_link
  description = "HTTP forwarding rule links"
}

output "https_forwarding_rule" {
  value = google_compute_global_forwarding_rule.https[*].self_link
  description = "HTTPS forwarding rule links"
}

output "tcp_proxy_forwarding_rule" {
  value = google_compute_global_forwarding_rule.tcp_proxy[*].self_link
  description = "TCP proxy forwarding rule links"
}

output "ssl_proxy_forwarding_rule" {
  value = google_compute_global_forwarding_rule.ssl_proxy[*].self_link
  description = "SSL proxy forwarding rule links"
}

output "tcp_internal_forwarding_rule" {
  value = google_compute_forwarding_rule.tcp_internal[*].self_link
  description = "Internal TCP forwarding rule links"
}

output "udp_internal_forwarding_rule" {
  value = google_compute_forwarding_rule.udp_internal[*].self_link
  description = "Internal UDP forwarding rule links"
}
