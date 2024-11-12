output "service_id" {
  value       = [for svc in google_project_service.example : svc.id]
  description = "IDs of all the Service instances."
}
