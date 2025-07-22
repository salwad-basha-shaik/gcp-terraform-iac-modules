# modules/gcp_monitoring_alert_policy/outputs.tf

output "alert_policy_ids" {
  description = "Map of alert policy IDs by their key."
  value       = { for k, v in google_monitoring_alert_policy.alert_policies : k => v.id }
}