output "policy_etag" {
  description = "The etag of the created IAM policy"
  value       = google_folder_iam_policy.policy.etag
}

output "policy_id" {
  description = "The ID of the IAM policy resource"
  value       = google_folder_iam_policy.policy.id
}

output "policy_folder_id" {
  description = "The folder ID where the IAM policy is applied"
  value       = google_folder_iam_policy.policy.folder
}

output "policy_policy_data" {
  description = "The IAM policy data applied to the folder"
  value       = google_folder_iam_policy.policy.policy_data
}