# Test variables for Cloud Function module

variable "project_id" {
  description = "GCP project ID for testing"
  type        = string
}

variable "region" {
  description = "GCP region for testing"
  type        = string
  default     = "us-central1"
}

variable "function_name_prefix" {
  description = "Prefix for function names in tests"
  type        = string
  default     = "test-cf"
}

variable "function_location" {
  description = "Location for Cloud Functions"
  type        = string
  default     = "us-central1"
}

variable "runtime" {
  description = "Runtime for Cloud Functions"
  type        = string
  default     = "python39"
  validation {
    condition = contains([
      "nodejs16", "nodejs18", "nodejs20",
      "python37", "python38", "python39", "python310", "python311",
      "go116", "go118", "go119", "go120", "go121",
      "java11", "java17",
      "dotnet3", "dotnet6",
      "ruby30", "ruby32",
      "php81", "php82"
    ], var.runtime)
    error_message = "Runtime must be a supported Cloud Functions runtime."
  }
}

variable "entrypoint" {
  description = "Entry point function name"
  type        = string
  default     = "main"
}

# Source configuration
variable "source_bucket" {
  description = "Cloud Storage bucket containing function source"
  type        = string
}

variable "source_object" {
  description = "Cloud Storage object containing function source"
  type        = string
}

variable "repo_name" {
  description = "Cloud Source Repository name"
  type        = string
  default     = null
}

variable "branch_name" {
  description = "Repository branch name"
  type        = string
  default     = "main"
}

variable "source_dir" {
  description = "Directory in repository containing function source"
  type        = string
  default     = null
}

# Environment and build variables
variable "env_variables" {
  description = "Runtime environment variables"
  type        = map(string)
  default = {
    ENV       = "test"
    LOG_LEVEL = "INFO"
  }
}

variable "build_env_variables" {
  description = "Build-time environment variables"
  type        = map(string)
  default = {
    BUILD_ENV = "test"
  }
}

# Secret Manager configuration
variable "secret_env_variables" {
  description = "Secret environment variables from Secret Manager"
  type = set(object({
    key_name   = string
    project_id = optional(string)
    secret     = string
    version    = string
  }))
  default = []
}

variable "secret_volumes" {
  description = "Secret volumes from Secret Manager"
  type = set(object({
    mount_path = string
    project_id = optional(string)
    secret     = string
    versions = set(object({
      version = string
      path    = string
    }))
  }))
  default = []
}

# Networking
variable "vpc_connector" {
  description = "VPC connector for function networking"
  type        = string
  default     = null
}

# Event triggers
variable "pubsub_topic" {
  description = "Pub/Sub topic for event triggers"
  type        = string
  default     = null
}

variable "function_service_account" {
  description = "Service account email for Cloud Function"
  type        = string
}

# IAM
variable "function_invokers" {
  description = "List of members who can invoke the function"
  type        = list(string)
  default     = []
}

variable "function_developers" {
  description = "List of members who can develop/manage the function"
  type        = list(string)
  default     = []
}

# Labels
variable "labels" {
  description = "Labels for Cloud Functions"
  type        = map(string)
  default = {
    costcenter          = "test"
    department          = "engineering"
    projectname         = "cloud-function-test"
    projectcode         = "cf-test-001"
    environment         = "test"
    application         = "test-app"
    application-role    = "function"
    cloud-service-name  = "gcp"
    data-classification = "internal"
    data-owner          = "test-team"
    deployment-date     = "2024-01-01"
    software-version    = "1.0.0"
  }
  validation {
    condition = alltrue([
      contains(keys(var.labels), "costcenter"),
      contains(keys(var.labels), "department"),
      contains(keys(var.labels), "projectcode"),
      contains(keys(var.labels), "projectname"),
      contains(keys(var.labels), "environment"),
      contains(keys(var.labels), "application"),
      contains(keys(var.labels), "application-role"),
      contains(keys(var.labels), "cloud-service-name"),
      contains(keys(var.labels), "data-classification"),
      contains(keys(var.labels), "data-owner"),
      contains(keys(var.labels), "deployment-date"),
      contains(keys(var.labels), "software-version")
    ])
    error_message = "Labels must include all required keys: costcenter, department, projectname, projectcode, environment, application, application-role, cloud-service-name, data-classification, data-owner, deployment-date, software-version."
  }
}
