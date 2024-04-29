output "roles" {
  value       = var.org_id == "" ? google_project_iam_member.project_iam_member : google_organization_iam_member.org_iam_member
  description = "Project roles."
}

output "project_id" {
  value       =  var.org_id == "" ? var.project_id : var.org_id
  description = "Project id."
}
