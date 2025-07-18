resource "google_project" "new_project" {
  name       = var.project_name
  project_id = var.project_id
  #folder_id  = "${var.parent_type}/${var.parent_folder_id}"
  org_id    = var.use_organization ? var.org_id : null
  folder_id = var.use_organization ? null : "${var.parent_type}/${var.parent_folder_id}"
  billing_account     = var.billing_account
  labels     = merge(var.labels, { created_by = "iac_tool_ran_by_ccoe_team" })
}

resource "google_project_service" "example" {
  for_each = toset(var.services_to_enable)
  
  project = google_project.new_project.project_id
  service = each.value
  disable_dependent_services = true
}

resource "time_sleep" "wait_60_seconds" {
  create_duration = "60s"
}

resource "google_project_iam_member" "dataflow_service_exec" {
  project = google_project.new_project.project_id
  depends_on = [time_sleep.wait_60_seconds]
  role    = "organizations/177206826703/roles/gcp_role_hlx_ge_default_sa_dataflow_service_exec_allenv_access"
  member  = "serviceAccount:service-${google_project.new_project.number}@dataflow-service-producer-prod.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "gcf-admin-robot" {
  project = google_project.new_project.project_id
  depends_on = [time_sleep.wait_60_seconds]
  role   = "organizations/177206826703/roles/gcp_role_hlx_ge_gcf_admin_robot_deployment_allenv_access"
  member = "serviceAccount:service-${google_project.new_project.number}@gcf-admin-robot.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "serverless-robot" {
  project = google_project.new_project.project_id
  depends_on = [time_sleep.wait_60_seconds]
  role   = "organizations/177206826703/roles/gcp_role_hlx_ge_serverless_robot_prod_deployment_allenv_access"
  member = "serviceAccount:service-${google_project.new_project.number}@serverless-robot-prod.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "cloudcomposer-accounts" {
  project = google_project.new_project.project_id
  depends_on = [time_sleep.wait_60_seconds]
  role   = "organizations/177206826703/roles/gcp_role_hlx_ge_composer_accounts_deployment_allenv_access"
  member = "serviceAccount:service-${google_project.new_project.number}@cloudcomposer-accounts.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "container-engine-robot" {
  project = google_project.new_project.project_id
  depends_on = [time_sleep.wait_60_seconds]
  role   = "organizations/177206826703/roles/gcp_role_hlx_ge_container_eng_robot_deployment_allenv_access"
  member = "serviceAccount:service-${google_project.new_project.number}@container-engine-robot.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "compute-engine-account" {
  project = google_project.new_project.project_id
  depends_on = [time_sleep.wait_60_seconds]
  for_each = toset([
    "roles/iam.serviceAccountUser",
    "roles/iam.serviceAccountTokenCreator"
  ])
  role   = each.value
  member = "serviceAccount:${google_project.new_project.number}-compute@developer.gserviceaccount.com"
}

resource "google_project_iam_member" "dataform-account" {
  project = google_project.new_project.project_id
  depends_on = [time_sleep.wait_60_seconds]
  for_each = toset([
    "roles/iam.serviceAccountUser",
    "roles/iam.serviceAccountTokenCreator"
  ])
  role   = each.value
  member = "serviceAccount:service-${google_project.new_project.number}@gcp-sa-dataform.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "dataflow_service_exec_svc" {
  project = var.svc_project_id
  depends_on = [time_sleep.wait_60_seconds]
  role    = "organizations/177206826703/roles/gcp_role_hlx_ge_default_sa_dataflow_service_exec_allenv_access"
  member  = "serviceAccount:service-${google_project.new_project.number}@dataflow-service-producer-prod.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "gcf-admin-robot-svc" {
  project = var.svc_project_id
  depends_on = [time_sleep.wait_60_seconds]
  role   = "organizations/177206826703/roles/gcp_role_hlx_ge_gcf_admin_robot_deployment_allenv_access"
  member = "serviceAccount:service-${google_project.new_project.number}@gcf-admin-robot.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "serverless-robot-svc" {
  project = var.svc_project_id
  depends_on = [time_sleep.wait_60_seconds]
  role   = "organizations/177206826703/roles/gcp_role_hlx_ge_serverless_robot_prod_deployment_allenv_access"
  member = "serviceAccount:service-${google_project.new_project.number}@serverless-robot-prod.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "cloudcomposer-accounts-svc" {
  project = var.svc_project_id
  depends_on = [time_sleep.wait_60_seconds]
  role   = "organizations/177206826703/roles/gcp_role_hlx_ge_composer_accounts_deployment_allenv_access"
  member = "serviceAccount:service-${google_project.new_project.number}@cloudcomposer-accounts.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "container-engine-robot-svc" {
  project = var.svc_project_id
  depends_on = [time_sleep.wait_60_seconds]
  role   = "organizations/177206826703/roles/gcp_role_hlx_ge_container_eng_robot_deployment_allenv_access"
  member = "serviceAccount:service-${google_project.new_project.number}@container-engine-robot.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "compute-engine-account-svc" {
  project = var.svc_project_id
  depends_on = [time_sleep.wait_60_seconds]
  for_each = toset([
    "roles/iam.serviceAccountUser",
    "roles/iam.serviceAccountTokenCreator"
  ])
  role   = each.value
  member = "serviceAccount:${google_project.new_project.number}-compute@developer.gserviceaccount.com"
}