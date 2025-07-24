data "google_project" "project" {
  project_id = var.project_id
}

resource "google_project_iam_member" "composer_agent_service_account" {
  count   = var.grant_sa_agent_permission ? 1 : 0
  project = data.google_project.project.project_id
  role    = "roles/composer.ServiceAgentV2Ext"
  member  = format("serviceAccount:service-%s@cloudcomposer-accounts.iam.gserviceaccount.com", data.google_project.project.number)
}

resource "google_project_iam_member" "composer_worker_service_account" {
  count   = var.grant_sa_agent_permission ? 1 : 0
  project = data.google_project.project.project_id
  role    = "roles/composer.worker"
  member  = format("serviceAccount:%s", local.cloud_composer_sa)
}

resource "google_project_iam_member" "composer_secret_accessor_service_account" {
  count   = var.grant_sa_agent_permission ? 1 : 0
  project = data.google_project.project.project_id
  role    = "roles/secretmanager.secretAccessor"
  member  = format("serviceAccount:%s", local.cloud_composer_sa)
}