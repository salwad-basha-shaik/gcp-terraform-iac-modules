With allocated ip range:

locals {
  project_vars = can(file("${get_terragrunt_dir()}/project.hcl")) ? read_terragrunt_config("project.hcl") : read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//storage/cloudsql?ref=main"
}

include {
  path = find_in_parent_folders()
}


inputs = {
  project_id          = local.project
  db_name             = "db-mvue-poc"
  db_machine_type     = "db-custom-1-3840"
  region              = "us-west1"
  vpc_id              = "projects/nonprod-shared-l2/global/networks/eqx-nonprod"
  allocated_ip_range = "ds-mvue-poc-postgresql"
  database_version    = "POSTGRES_13"
  availability_type   = "ZONAL"
  deletion_protection = false
  binary_log_enable   = false

  labels = {
    costcenter   = "607"
    department   = "it-analytics"
    projectname  = local.project
    projectcode  = local.project
    environment  = "dev"
    application  = "mvue"
    application-role = ""
    cloud-service-name = "gcp"
    data-classification = "internal"
    data-owner  = "rosjohn"
    deployment-date = "15-01-2025"
    software-version = "na"
  }
}



