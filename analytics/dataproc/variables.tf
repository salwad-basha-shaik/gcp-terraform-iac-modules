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
  description = "Google Cloud Region"
  type        = list(string)
}

variable "labels" {
  description = "Labels for Dataproc Cluster"
  type        = map(string)
  default     = {}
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