variable "services_to_enable" {
  description = "Map of API services to enable. Key is for identification, value is the service name (e.g., 'compute.googleapis.com')"
  type        = map(string)
  
  validation {
    condition = alltrue([
      for service in values(var.services_to_enable) : 
      can(regex("^[a-zA-Z0-9-]+\\.googleapis\\.com$", service))
    ])
    error_message = "All services must be valid Google API service names ending with '.googleapis.com'."
  }
}

variable "project_id" {
  description = "Project ID where the API services will be enabled"
  type        = string
  
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Project ID must be 6-30 characters, start with a letter, and contain only lowercase letters, numbers, and hyphens."
  }
}

variable "disable_dependent_services" {
  description = "Whether to disable dependent services when disabling a service"
  type        = bool
  default     = true
}

variable "disable_on_destroy" {
  description = "Whether to disable the service when the resource is destroyed"
  type        = bool
  default     = false
}

variable "timeouts" {
  description = "Timeout settings for API service operations"
  type = object({
    create = optional(string, "20m")
    update = optional(string, "20m")
    delete = optional(string, "20m")
  })
  default = {
    create = "20m"
    update = "20m"
    delete = "20m"
  }
}
