# --- Variables ---
variable "project_id" {
  description = "Your Google Cloud Project ID"
  type        = string
}

variable "region" {
  description = "The Google Cloud region for Dataform (e.g., us-central1)"
  type        = string
  default     = "us-west1" # Dataform is regional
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
}

variable "github_default_branch" {
  description = "The default branch of your GitHub repository (e.g., main, master)"
  type        = string
  default     = "main"
}

variable "github_token_secret_id" {
  description = "The ID of the Secret Manager secret containing your GitHub Personal Access Token"
  type        = string
}

variable "deletion_policy" {
  description = "Deletion policy for the Dataform repository (e.g., 'DELETE', 'FORCE')"
  type        = string
  default     = "FORCE"
}

variable "labels" {
  type        = map(string)
  description = "The resource labels (a map of key/value pairs) to be applied to the Dataform repository."
  default     = {}
}

variable "bigquery_dataset_id" {
  description = "ID of the BigQuery dataset where Dataform will write tables"
  type        = string
  default     = "my_dataform_output_dataset"
}

variable "release_config_name" {
  description = "Name of the Dataform release configuration (e.g., production, staging)"
  type        = string
  default     = "production-release"
}

variable "workflow_config_name" {
  description = "Name of the Dataform workflow configuration (e.g., daily-run)"
  type        = string
  default     = "daily-workflow"
}

variable "workflow_cron_schedule" {
  description = "Cron schedule for the Dataform workflow (e.g., 0 8 * * * for 8 AM daily)"
  type        = string
}

variable "workflow_time_zone" {
  description = "Time zone for the workflow schedule (e.g., America/New_York, Asia/Kolkata)"
  type        = string
}

variable "release_cron_schedule" {
  description = "Cron schedule for the Dataform release config (e.g., 0 8 * * * for 8 AM daily)"
  type        = string
}

variable "release_time_zone" {
  description = "Time zone for the release config schedule (e.g., America/New_York, Asia/Kolkata)"
  type        = string
}

variable "data_project_id" {
  description = "The ID of the Google Cloud project where Dataform will operate"
  type        = string
}

variable "table_name" {
    description = "Name of the table to be created in BigQuery by Dataform"
    type        = string
}

variable "release_config_vars" {
  description = "Variables to be passed to the Dataform release configuration"
  type = map(string)
}

variable "workflow_config_tags" {
  description = "Workflow configuration tags to be applied to the Dataform workflow"
  type = list(string)
}

variable "transitive_dependencies_included" {
    description = "Whether to include transitive dependencies in the workflow run"
    type = bool
}

variable "transitive_dependents_included" {
    description = "Whether to include transitive variables in the workflow run"
    type = bool
}

variable "fully_refresh_incremental_tables_enabled" {
    description = "Whether to enable fully refresh for incremental tables"
    type = bool
}
