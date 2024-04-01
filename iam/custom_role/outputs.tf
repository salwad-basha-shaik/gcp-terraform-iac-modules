output "custom_role_id" {
  description = "The ID of the created custom IAM role."
  value       = google_project_iam_custom_role.custom_role.role_id
}

output "custom_role_name" {
  description = "The name of the created custom IAM role."
  value       = google_project_iam_custom_role.custom_role.name
}



(var.target_level == "project") ? google_project_iam_custom_role.custom_role.role_id : google_organization_iam_custom_role.org-custom-role[0].role_id
