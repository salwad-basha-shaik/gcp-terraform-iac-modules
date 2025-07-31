# --- Secret Manager: Fetch GitHub Token Secret ---
data "google_secret_manager_secret_version" "github_token" {
  secret = var.github_token_secret_id
}

locals {
  dataform_service_account  = format("service-%s@gcp-sa-dataform.iam.gserviceaccount.com", data.google_project.project.number)
}

# --- Dataform Repository linked to GitHub ---
resource "google_dataform_repository" "dataform_github_repo" {
  provider = google-beta

  project  = var.project_id
  region   = var.region
  name     = var.dataform_repository_name
  display_name = var.dataform_repo_display_name == "" ? var.dataform_repository_name : var.dataform_repo_display_name
  deletion_policy = var.deletion_policy
  labels = var.labels
  service_account = local.dataform_service_account

  git_remote_settings {
    url                          = var.github_repo_url
    default_branch               = var.github_default_branch
    authentication_token_secret_version = data.google_secret_manager_secret_version.github_token.id
  }
  
}

# --- Dataform Release Configuration ---
resource "google_dataform_repository_release_config" "dataform_release_config" {
  provider = google-beta

  project    = var.project_id
  region     = var.region
  repository = google_dataform_repository.dataform_github_repo.name
  name       = var.release_config_name
  git_commitish = var.github_default_branch
  cron_schedule = var.release_cron_schedule
  time_zone     = var.release_time_zone

  code_compilation_config {
    default_database   = var.data_project_id
    default_schema     = var.bigquery_dataset_id
    assertion_schema   = "${var.bigquery_dataset_id}_assertions" 
    table_prefix       = "release_"
    vars = var.release_config_vars
  }
}

# --- Dataform Workflow Configuration ---
resource "google_dataform_repository_workflow_config" "dataform_workflow_config" {
  provider = google-beta

  project    = var.project_id
  region     = var.region
  repository = google_dataform_repository.dataform_github_repo.name
  name       = var.workflow_config_name

  # Reference the release configuration to use for this workflow.
  release_config = google_dataform_repository_release_config.dataform_release_config.name

  # Configure the schedule for the workflow
  cron_schedule = var.workflow_cron_schedule
  time_zone     = var.workflow_time_zone

  invocation_config {
    
    included_targets {
      database = var.data_project_id
      schema   = var.bigquery_dataset_id
      name     = var.table_name
    }
    included_tags = var.workflow_config_tags

    transitive_dependencies_included = var.transitive_dependencies_included
    transitive_dependents_included   = var.transitive_dependents_included
    fully_refresh_incremental_tables_enabled = var.fully_refresh_incremental_tables_enabled
  }
}

# --- Example: BigQuery Dataset for Dataform Output (if not already existing) ---
# resource "google_bigquery_dataset" "dataform_output_dataset" {
#   project    = var.project_id
#   dataset_id = var.bigquery_dataset_id
#   location   = var.region
#   access {
#     role          = "WRITER"
#     user_by_email = "service-${data.google_project.project.number}@gcp-sa-dataform.iam.gserviceaccount.com"
#   }
#   labels = var.labels
# }