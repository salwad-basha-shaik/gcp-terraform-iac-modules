output "policy_etag" {
  description = "The etag of the created IAM policy"
  value       = google_organization_iam_policy.policy.etag
}

output "policy_id" {
  description = "The ID of the IAM policy resource"
  value       = google_organization_iam_policy.policy.id
}

output "policy_org_id" {
  description = "The organization ID where the IAM policy is applied"
  value       = google_organization_iam_policy.policy.org_id
}

output "policy_policy_data" {
  description = "The IAM policy data applied to the organization"
  value       = google_organization_iam_policy.policy.policy_data
}