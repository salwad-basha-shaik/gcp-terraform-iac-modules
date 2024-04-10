output "roles" {
  value       = google_organization_iam_member.org_iam_member
  description = "Org roles."
}

output "project_id" {
  value       = var.org_id
  description = "Org id."
}
