module "common" {
  source = "../common"

  platform = var.labels.platform
  environment = var.labels.environment
}

# --- Secret Manager: Fetch GitHub Token Secret ---
data "google_secret_manager_secret_version" "github_token" {
  secret = var.github_token_secret_id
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
  service_account = var.dataform_service_account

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
    assertion_schema   = var.assertion_schema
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
  release_config = "projects/${var.project_id}/locations/${var.region}/repositories/${google_dataform_repository.dataform_github_repo.name}/releaseConfigs/${var.release_config_name}"

  # Configure the schedule for the workflow
  cron_schedule = var.workflow_cron_schedule
  time_zone     = var.workflow_time_zone
}