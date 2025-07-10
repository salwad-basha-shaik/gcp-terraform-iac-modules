# Test variables for API Services module

variable "project_id" {
  description = "GCP Project ID for testing"
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Project ID must be 6-30 characters, start with a letter, and contain only lowercase letters, numbers, and hyphens."
  }
}

variable "region" {
  description = "GCP region for testing"
  type        = string
  default     = "us-central1"
}

variable "services_to_enable" {
  description = "Map of core API services to enable for testing"
  type        = map(string)
  default = {
    # Core compute services
    compute   = "compute.googleapis.com"
    container = "container.googleapis.com"

    # Storage services
    storage  = "storage.googleapis.com"
    bigquery = "bigquery.googleapis.com"
    cloudsql = "sqladmin.googleapis.com"

    # Serverless services
    functions = "cloudfunctions.googleapis.com"
    run       = "run.googleapis.com"
    appengine = "appengine.googleapis.com"

    # Networking
    dns = "dns.googleapis.com"

    # IAM
    iam = "iam.googleapis.com"

    # Resource management
    cloudresourcemanager = "cloudresourcemanager.googleapis.com"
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
    create = "10m"
    update = "10m"
    delete = "10m"
  }
}
