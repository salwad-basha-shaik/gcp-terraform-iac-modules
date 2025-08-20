output "policy_etag" {
  description = "The etag of the created IAM policy"
  value       = google_project_iam_policy.policy.etag
}

output "policy_id" {
  description = "The ID of the IAM policy resource"
  value       = google_project_iam_policy.policy.id
}

output "policy_project" {
  description = "The project ID where the IAM policy is applied"
  value       = google_project_iam_policy.policy.project
}

output "policy_policy_data" {
  description = "The IAM policy data applied to the project"
  value       = google_project_iam_policy.policy.policy_data
}