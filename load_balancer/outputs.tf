output "alb_ip" {
  value       = try(module.alb_external_global[0].ip_address, null)
  description = "Global IPv4 address of the ALB"
}

output "nlb_ips" {
  value       = try(module.nlb_regional[0].forwarding_rule_ips, {})
  description = "Map of forwarding rule name -> IP for NLB"
}
