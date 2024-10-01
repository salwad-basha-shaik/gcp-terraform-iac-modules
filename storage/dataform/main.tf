
resource "google_secret_manager_secret" "secret" {
  provider  = google-beta
  project   = var.project_id
  secret_id = var.gh_secret_id

  replication {

    user_managed {
      replicas {
        location = var.secret_region
      }
    }
  }
}

resource "google_secret_manager_secret_version" "secret_version" {
  provider = google-beta
  secret   = google_secret_manager_secret.secret.id

  secret_data = var.secret_data
}

resource "google_dataform_repository" "repository" {
  provider = google-beta
  project   = var.project_id
  name     = var.dataform_repository_name
  region   = "us-central1"

  git_remote_settings {
      url = var.remote_git_repository_url
      default_branch = var.remote_git_repository_branch
      authentication_token_secret_version = google_secret_manager_secret_version.secret_version.id
  }
}

resource "google_dataform_repository_release_config" "release_config" {
  provider = google-beta
  project   = var.project_id
  region     = google_dataform_repository.repository.region
  repository = google_dataform_repository.repository.name

  name          = var.release_config_name
  git_commitish = var.dataform_repository_branch

  code_compilation_config {
    default_database = var.default_database
    default_schema   = var.default_schema
    default_location = "US"
    assertion_schema = var.assertion_schema
  }
}

resource "google_dataform_repository_workflow_config" "workflow" {
  provider = google-beta
  project   = var.project_id
  region         = google_dataform_repository.repository.region
  repository     = google_dataform_repository.repository.name
  name           = var.workflow_name
  release_config = google_dataform_repository_release_config.release_config.id

}