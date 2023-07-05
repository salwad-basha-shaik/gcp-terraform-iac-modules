output "custom_role_bindings" {
  description = "Bindings of custom roles to members"
  value       = [for custom_role in google_project_iam_binding.custom_role_binding : {
    role   = custom_role.role
    member = custom_role.members
  }]
}