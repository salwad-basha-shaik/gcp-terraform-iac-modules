# --- Variables ---
  variable "project_id" {
    description = "Your Google Cloud Project ID"
    type        = string
  }

variable "region" {
  description = "The Google Cloud region for Dataform (e.g., us-central1)"
  type        = string
  default     = "us-central1" # Dataform is regional
  validation {
      condition     = contains(["us-central1"], var.region)
      error_message = "Invalid region. Allowed regions are: us-central1"
    }
}

variable "dataform_service_account" {
  description = "Service Account for dataform"
  type        = string
}

variable "dataform_repository_name" {
  description = "Name of the Dataform repository"
  type        = string
}

variable "dataform_repo_display_name" {
  description = "Display Name of the Dataform repository"
  type        = string
  default = ""
}

variable "github_repo_url" {
  description = "The HTTPS URL of your GitHub repository (e.g., https://github.com/equinix-enterpriseapps/helix-platform-playground.git)"
  type        = string
  validation {
      condition     = can(regex("^https://github.com/equinix-enterpriseapps/.+\\.git$", var.github_repo_url))
      error_message = "github_repo_url must be a valid GitHub HTTPS URL ending with .git."
    }
}

variable "github_default_branch" {
  description = "The default branch of your GitHub repository (e.g., main, master)"
  type        = string
  default     = "main"
}

variable "github_token_secret_id" {
  description = "The ID of the Secret Manager secret containing your GitHub Access Token"
  type        = string
}

variable "deletion_policy" {
  description = "Deletion policy for the Dataform repository (e.g., 'DELETE', 'FORCE')"
  type        = string
  default     = "FORCE"
  validation {
      condition     = contains(["DELETE", "FORCE"], var.deletion_policy)
      error_message = "Invalid deletion policy. Allowed values are: DELETE, FORCE"
    }
}

variable "labels" {
  type        = map(string)
  description = "The resource labels (a map of key/value pairs) to be applied to the Dataform repository."
  default     = {}
}

variable "data_project_id" {
  description = "The ID of the Google Cloud project where Dataform will operate"
  type        = string
}

variable "bigquery_dataset_id" {
  description = "ID of the BigQuery dataset where Dataform will write tables"
  type        = string
  default     = null
}

variable "assertion_schema" {
  description = "ID of the BigQuery dataset where Dataform will write tables"
  type        = string
  default     = null
}

variable "release_config_name" {
  description = "Name of the Dataform release configuration (e.g., production, staging)"
  type        = string
  default = "helix-dataform-release-config"
}

variable "workflow_config_name" {
  description = "Name of the Dataform workflow configuration (e.g., daily-run)"
  type        = string
  default = "helix-dataform-workflow-config"
}

variable "workflow_cron_schedule" {
  description = "Cron schedule for the Dataform workflow (e.g., 0 8 * * * for 8 AM daily)"
  type        = string
  default     = null
}

variable "workflow_time_zone" {
  description = "Time zone for the workflow schedule (e.g., America/New_York, Asia/Kolkata)"
  type        = string
  default     = "UTC"
}

variable "release_cron_schedule" {
  description = "Cron schedule for the Dataform release config (e.g., 0 8 * * * for 8 AM daily)"
  type        = string
  default     = null
}

variable "release_time_zone" {
  description = "Time zone for the release config schedule (e.g., America/New_York, Asia/Kolkata)"
  type        = string
  default     = "UTC"
}

variable "release_config_vars" {
  description = "Variables to be passed to the Dataform release configuration"
  type = map(string)
}

