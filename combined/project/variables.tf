variable "parent_folder_id" {
  description = "ID of the parent folder"
  type        = string
  default     = null
}

variable "project_id" {
  description = "ID of the project"
  type        = string
}

variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "parent_type" {
  type        = string
  description = "Type of the parent resource. One of `organizations` or `folders`."
  default     = null
}

variable "labels" {
  description = "A set of key/value label pairs to assign to the project."
  type        = map(string)
  default     = null
  validation {
    condition = contains(keys(var.labels), "costcenter")  && contains(keys(var.labels), "department") && contains(keys(var.labels), "projectcode") && contains(keys(var.labels), "projectname") && contains(keys(var.labels), "environment") && contains(keys(var.labels), "application") && contains(keys(var.labels), "application-role") && contains(keys(var.labels), "cloud-service-name") && contains(keys(var.labels), "data-classification") && contains(keys(var.labels), "data-owner") && contains(keys(var.labels), "deployment-date") && contains(keys(var.labels), "software-version")
    error_message = "Labels must include  'costcenter', 'department', 'projectname', 'projectcode', 'environment', 'application', 'application-role', 'cloud-service-name', 'data-classification', 'data-owner', 'deployment-date'and 'software-version' ."
  }
}

variable "use_organization" {
  description = "Set to true if the project is organized at the organization level, false if in a folder."
  type        = bool
  default     = false
}

variable "org_id" {
  description = "ID of the Organization"
  type        = string
  default     = null
}

variable "billing_account" {
  description = "The ID of the billing account to associate this project with"
  type        = string
}

variable "services_to_enable" {
  type = map(string)
  default = {
    service_analyticshub         = "analyticshub.googleapis.com"
    service_apigee               = "apigee.googleapis.com"
    service_appengine            = "appengine.googleapis.com"
    service_appengineflex        = "appengineflex.googleapis.com"
    service_appenginereporting   = "appenginereporting.googleapis.com"
    service_artifactregistry     = "artifactregistry.googleapis.com"
    service_autoscaling          = "autoscaling.googleapis.com"
    service_bigquery             = "bigquery.googleapis.com"
    service_bigqueryconnection   = "bigqueryconnection.googleapis.com"
    service_bigquerydatapolicy   = "bigquerydatapolicy.googleapis.com"
    service_bigquerydatatransfer = "bigquerydatatransfer.googleapis.com"
    service_bigquerymigration    = "bigquerymigration.googleapis.com"
    service_bigqueryreservation  = "bigqueryreservation.googleapis.com"
    service_bigquerystorage      = "bigquerystorage.googleapis.com"
    service_cloudaicompanion     = "cloudaicompanion.googleapis.com"
    service_cloudapis            = "cloudapis.googleapis.com"
    service_cloudasset           = "cloudasset.googleapis.com"
    service_cloudbuild           = "cloudbuild.googleapis.com"
    service_cloudfunctions       = "cloudfunctions.googleapis.com"
    service_cloudprofiler        = "cloudprofiler.googleapis.com"
    service_cloudresourcemanager = "cloudresourcemanager.googleapis.com"
    service_cloudscheduler       = "cloudscheduler.googleapis.com"
    service_cloudtrace           = "cloudtrace.googleapis.com"
    service_composer             = "composer.googleapis.com"
    service_compute              = "compute.googleapis.com"
    service_container            = "container.googleapis.com"
    service_containeranalysis    = "containeranalysis.googleapis.com"
    service_containerfilesystem  = "containerfilesystem.googleapis.com"
    service_containerregistry    = "containerregistry.googleapis.com"
    service_containerscanning    = "containerscanning.googleapis.com"
    service_dataflow             = "dataflow.googleapis.com"
    service_dataform             = "dataform.googleapis.com"
    service_datapipelines        = "datapipelines.googleapis.com"
    service_dataplex             = "dataplex.googleapis.com"
    service_datastore            = "datastore.googleapis.com"
    service_deploymentmanager    = "deploymentmanager.googleapis.com"
    service_dns                  = "dns.googleapis.com"
    service_eventarc             = "eventarc.googleapis.com"
    service_gkebackup            = "gkebackup.googleapis.com"
    service_iam                  = "iam.googleapis.com"
    service_iamcredentials       = "iamcredentials.googleapis.com"
    service_iap                  = "iap.googleapis.com"
    service_logging              = "logging.googleapis.com"
    service_monitoring           = "monitoring.googleapis.com"
    service_networkconnectivity  = "networkconnectivity.googleapis.com"
    service_networkmanagement    = "networkmanagement.googleapis.com"
    service_osconfig             = "osconfig.googleapis.com"
    service_oslogin              = "oslogin.googleapis.com"
    service_pubsub               = "pubsub.googleapis.com"
    service_recommender          = "recommender.googleapis.com"
    service_run                  = "run.googleapis.com"
    service_secretmanager        = "secretmanager.googleapis.com"
    service_servicemanagement    = "servicemanagement.googleapis.com"
    service_servicenetworking    = "servicenetworking.googleapis.com"
    service_serviceusage         = "serviceusage.googleapis.com"
   # service_source               = "source.googleapis.com"
    service_sql_component        = "sql-component.googleapis.com"
    service_sqladmin             = "sqladmin.googleapis.com"
    service_storage_api          = "storage-api.googleapis.com"
    service_storage_component    = "storage-component.googleapis.com"
    service_storage              = "storage.googleapis.com"
    service_vpcaccess            = "vpcaccess.googleapis.com"
  }
}

variable "iam_members" {
  description = "The list of IAM members to grant permissions on the bucket."
  type = list(object({
    role   = string
    member = string
  }))
  default = [
    {
      role   = "organizations/177206826703/roles/gcp_role_hlx_ge_default_sa_dataflow_service_exec_allenv_access"
      member = "serviceAccount:service-${google_project.new_project.number}@dataflow-service-producer-prod.iam.gserviceaccount.com"
    },
    {
      role   = "organizations/177206826703/roles/gcp_role_hlx_ge_gcf_admin_robot_deployment_allenv_access"
      member = "serviceAccount:service-${google_project.new_project.number}@gcf-admin-robot.iam.gserviceaccount.com"
    },
    {
      role   = "organizations/177206826703/roles/gcp_role_hlx_ge_serverless_robot_prod_deployment_allenv_access"
      member = "serviceAccount:service-${google_project.new_project.number}@serverless-robot-prod.iam.gserviceaccount.com"
    },
    {
      role   = "organizations/177206826703/roles/gcp_role_hlx_ge_composer_accounts_deployment_allenv_access"
      member = "serviceAccount:service-${google_project.new_project.number}@cloudcomposer-accounts.iam.gserviceaccount.com"
    },
    {
      role   = "organizations/177206826703/roles/gcp_role_hlx_ge_container_eng_robot_deployment_allenv_access"
      member = "serviceAccount:service-${google_project.new_project.number}@container-engine-robot.iam.gserviceaccount.com"
    }

 ]
}





