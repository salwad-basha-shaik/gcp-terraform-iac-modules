# --- IAM Permissions ---

# Dataform needs permissions to access BigQuery and Secret Manager.
data "google_project" "project" {
  project_id = var.project_id
}

# Grant BigQuery permissions to the Dataform service account
resource "google_project_iam_member" "dataform_bigquery_editor" {
  project = var.project_id
  role    = "roles/bigquery.dataEditor"
  member  = "serviceAccount:service-${data.google_project.project.number}@gcp-sa-dataform.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "dataform_bigquery_viewer" {
  project = var.project_id
  role    = "roles/bigquery.dataViewer"
  member  = "serviceAccount:service-${data.google_project.project.number}@gcp-sa-dataform.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "dataform_bigquery_job_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:service-${data.google_project.project.number}@gcp-sa-dataform.iam.gserviceaccount.com"
}

# Grant Dataform service account access to the GitHub PAT secret
resource "google_secret_manager_secret_iam_member" "dataform_secret_accessor" {
  project = var.project_id
  secret_id = data.google_secret_manager_secret_version.github_token.secret
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:service-${data.google_project.project.number}@gcp-sa-dataform.iam.gserviceaccount.com"
}