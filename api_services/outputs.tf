output "service_ids" {
  value       = [for svc in google_project_service.api_services : svc.id]
  description = "List of IDs of all enabled API services"
}

output "enabled_services" {
  value       = [for svc in google_project_service.api_services : svc.service]
  description = "List of enabled API services"
}

output "project_id" {
  value       = var.project_id
  description = "Project ID where services were enabled"
}
