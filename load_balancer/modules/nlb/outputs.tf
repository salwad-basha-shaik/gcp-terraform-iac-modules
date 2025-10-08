output "forwarding_rule_ips" {
  value = { for k, v in google_compute_forwarding_rule.fr : k => v.ip_address }
}
