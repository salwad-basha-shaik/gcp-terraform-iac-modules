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
  for_each = var.services_to_enable
  
  project = google_project.new_project.project_id
  service = each.value
  disable_dependent_services = true
}



resource "google_project_iam_member" "project_iam_member" {
  project_number = google_project.new_project.number
  project = google_project.new_project.project_id
  for_each = var.project_id != "" ? {  
    for m in var.iam_members : "${m.role} ${m.member}" => m
  } : {}
  role    = each.value.role
  member  = each.value.member
}


resource "google_project_iam_member" "dataflow_service_exec" {
  project = google_project.new_project.project_id
  role    = "organizations/177206826703/roles/gcp_role_hlx_ge_default_sa_dataflow_service_exec_allenv_access"
  member  = "serviceAccount:service-${google_project.new_project.number}@dataflow-service-producer-prod.iam.gserviceaccount.com"
}
