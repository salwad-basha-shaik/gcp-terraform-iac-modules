# Test outputs for API Services module

# Core module outputs
output "core_service_ids" {
  description = "List of IDs of core enabled API services"
  value       = module.api_services.service_ids
}

output "core_enabled_services" {
  description = "List of core enabled API services"
  value       = module.api_services.enabled_services
}

output "project_id" {
  description = "Project ID where services were enabled"
  value       = module.api_services.project_id
}

# Additional module outputs
output "additional_service_ids" {
  description = "List of IDs of additional enabled API services"
  value       = module.additional_api_services.service_ids
}

output "additional_enabled_services" {
  description = "List of additional enabled API services"
  value       = module.additional_api_services.enabled_services
}

# Combined outputs for easy reference
output "all_enabled_services" {
  description = "All enabled API services from both modules"
  value = concat(
    module.api_services.enabled_services,
    module.additional_api_services.enabled_services
  )
}

output "total_services_count" {
  description = "Total number of API services enabled"
  value = length(concat(
    module.api_services.enabled_services,
    module.additional_api_services.enabled_services
  ))
}

# Service enablement status
output "service_enablement_summary" {
  description = "Summary of API service enablement"
  value = {
    project_id           = var.project_id
    core_services_count  = length(module.api_services.enabled_services)
    extra_services_count = length(module.additional_api_services.enabled_services)
    total_services_count = length(concat(
      module.api_services.enabled_services,
      module.additional_api_services.enabled_services
    ))
    timestamp = timestamp()
  }
}
