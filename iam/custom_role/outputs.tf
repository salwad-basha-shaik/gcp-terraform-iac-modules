output "custom_role_id" {
  description = "The ID of the created custom IAM role."
  value       = var.target_level == "project" ?  google_project_iam_custom_role.custom_role[0].role_id : google_organization_iam_custom_role.custom_role[0].role_id
}

output "custom_role_name" {
  description = "The name of the created custom IAM role."
  value       = var.target_level == "project" ?  google_project_iam_custom_role.custom_role[0].name : google_organization_iam_custom_role.custom_role[0].name
}




