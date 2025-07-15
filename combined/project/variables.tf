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
  type        = list(string)
  default     = [
        "analyticshub.googleapis.com",
        "apigee.googleapis.com",
        "appengine.googleapis.com",
        "appengineflex.googleapis.com",
        "appenginereporting.googleapis.com",
        "artifactregistry.googleapis.com",
        "autoscaling.googleapis.com",
        "bigquery.googleapis.com",
        "bigqueryconnection.googleapis.com",
        "bigquerydatapolicy.googleapis.com",
        "bigquerydatatransfer.googleapis.com",
        "bigquerymigration.googleapis.com",
        "bigqueryreservation.googleapis.com",
        "bigquerystorage.googleapis.com",
        "cloudaicompanion.googleapis.com",
        "cloudapis.googleapis.com",
        "cloudasset.googleapis.com",
        "cloudbuild.googleapis.com",
        "cloudfunctions.googleapis.com",
        "cloudprofiler.googleapis.com",
        "cloudresourcemanager.googleapis.com",
        "cloudscheduler.googleapis.com",
        "cloudtrace.googleapis.com",
        "composer.googleapis.com",
        "compute.googleapis.com",
        "container.googleapis.com",
        "containeranalysis.googleapis.com",
        "containerfilesystem.googleapis.com",
        "containerregistry.googleapis.com",
        "containerscanning.googleapis.com",
        "dataflow.googleapis.com",
        "dataform.googleapis.com",
        "datapipelines.googleapis.com",
        "dataplex.googleapis.com",
        "datastore.googleapis.com",
        "deploymentmanager.googleapis.com",
        "dns.googleapis.com",
        "eventarc.googleapis.com",
        "gkebackup.googleapis.com",
        "iam.googleapis.com",
        "iamcredentials.googleapis.com",
        "iap.googleapis.com",
        "logging.googleapis.com",
        "monitoring.googleapis.com",
        "networkconnectivity.googleapis.com",
        "networkmanagement.googleapis.com",
        "osconfig.googleapis.com",
        "oslogin.googleapis.com",
        "pubsub.googleapis.com",
        "recommender.googleapis.com",
        "run.googleapis.com",
        "secretmanager.googleapis.com",
        "servicemanagement.googleapis.com",
        "servicenetworking.googleapis.com",
        "serviceusage.googleapis.com",
        "sql-component.googleapis.com",
        "sqladmin.googleapis.com",
        "storage-api.googleapis.com",
        "storage-component.googleapis.com",
        "storage.googleapis.com",
        "vpcaccess.googleapis.com"
    ]
}






