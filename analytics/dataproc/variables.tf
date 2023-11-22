variable "account_id" {
  description = "Google Cloud Service Account ID"
  type        = string
}

variable "display_name" {
  description = "Service Account Display Name"
  type        = string
}

variable "cluster_name" {
  description = "Dataproc Cluster Name"
  type        = string
}

variable "region" {
  description = "Google Cloud Region"
  type        = string
}

variable "tags" {
  description = "Network tags"
  type        = list(string)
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

variable "cluster_staging_bucket" {
  description = "Staging Bucket for Dataproc Cluster"
  type        = string
}

variable "master_num_instances" {
  description = "Number of Master Instances"
  type        = number
}

variable "master_machine_type" {
  description = "Master Instance Machine Type"
  type        = string
}

variable "master_boot_disk_type" {
  description = "Master Boot Disk Type"
  type        = string
}

variable "master_boot_disk_size_gb" {
  description = "Master Boot Disk Size (in GB)"
  type        = number
}

variable "worker_count" {
  description = "Number of Worker Instances"
  type        = number
}

variable "worker_machine_type" {
  description = "Worker Instance Machine Type"
  type        = string
}

variable "min_cpu_platform" {
  description = "Minimum CPU Platform for Worker Instances"
  type        = string
}

variable "worker_boot_disk_type" {
  description = "Worker Boot Disk Type"
  type        = string
}

variable "worker_boot_disk_size_gb" {
  description = "Worker Boot Disk Size (in GB)"
  type        = number
}

variable "worker_num_local_ssds" {
  description = "Number of Local SSDs for Worker Instances"
  type        = number
}

variable "preemptible_worker_num_instances" {
  description = "Number of Preemptible Worker Instances"
  type        = number
}

variable "image_version" {
  description = "Dataproc Image Version"
  type        = string
}

variable "zone" {
  description = "Google Cloud Zone"
  type        = string
}

variable "subnet_name" {
  description = "Dataproc Subnetwork Name"
  type        = string
}

variable "script_path" {
  description = "Initialization Script Path"
  type        = string
}

//

# Project id
variable "project_id" {
  type = string
}

# Location
variable "location"{
    type = string
}

# Bucket Name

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

// Additional Variables for PySpark Jobs
variable "pyspark_jobs" {
  type = list(object({
    main_python_file_uri = string
  }))
}
