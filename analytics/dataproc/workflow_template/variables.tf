# Project id
variable "project_id" {
  type = string
}

#Dataproc workflow template
variable "dataproc_wt_name"{
    type = string
}

# Location
variable "location"{
    type = string
}

#Dataproc workflow template cluster name
variable "dwt_cluster_name"{
    type = string
}

#Dataproc workflow template service account name
variable "dwt_service_account_name"{
    type = string
}

#Dataproc workflow template subnet name
variable "subnetwork_name"{
    type = string
}

variable "job_id"{
    type = string
}

variable "initialization_action_executable_file"{
    type = string
}

variable "main_python_file" {
    type = string
  
}

variable "jar_file" {
  type = string
}

variable "args"{
    type = list(any)
}

#Bucket Name

variable "dwt_stg_bucket" {
  type = string
}

#Bucket folders
variable "dwt_bucket_folders" {
  type = list(any)
}

#Object upload to bucket
variable "dwt_bucket_file"{
    type = list(any)
}

variable "dwt_file_source_path"{
    type = list(any)
}

variable "labels" {
  description = "A set of key/value label pairs to assign to the project."
  type        = object({
    costcenter   = string
    department   = string
    projectname  = string
    projectcode  = string
    environment  = string
    application  = string
    application-role = string
    cloud-service-name = string
    data-classification = string
    data-owner  = string
    deployment-date = string
    software-version = string
    owner = string
  })
  validation {
    condition = contains(keys(var.labels), "costcenter")  && contains(keys(var.labels), "department") && contains(keys(var.labels), "projectcode") && contains(keys(var.labels), "projectname") && contains(keys(var.labels), "environment") && contains(keys(var.labels), "application") && contains(keys(var.labels), "application-role") && contains(keys(var.labels), "cloud-service-name") && contains(keys(var.labels), "data-classification") && contains(keys(var.labels), "data-owner") && contains(keys(var.labels), "deployment-date") && contains(keys(var.labels), "software-version") && contains(keys(var.labels), "owner")
    error_message = "Labels must include  'costcenter', 'department', 'projectname', 'projectcode', 'environment', 'application', 'application-role', 'cloud-service-name', 'data-classification', 'data-owner', 'deployment-date'and 'software-version' ."
  }
}