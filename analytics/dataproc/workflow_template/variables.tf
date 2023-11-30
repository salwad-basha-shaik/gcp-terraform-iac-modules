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