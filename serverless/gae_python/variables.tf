variable "project_id" {
  description = "Google Cloud Project ID"
  type        = string
}

variable "account_id" {
  description = "Google Cloud Service Account ID"
  type        = string
}

variable "version_id" {
  description = "App Engine version ID"
  type        = string
}

variable "serivce_name" {
  description = "App Engine service name"
  type        = string
}

variable "runtime" {
  description = "App Engine runtime"
  type        = string
}

variable "runtime_api_version" {
  description = "App Engine runtime API version"
  type        = string
}

variable "app_yaml_path" {
  description = "Path to app.yaml file"
  type        = string
}

variable "max_total_instances" {
  description = "Max total instances for automatic scaling"
  type        = number
}

variable "min_total_instances" {
  description = "Min total instances for automatic scaling"
  type        = number
}

variable "bucket_name" {
  description = "Google Cloud Storage bucket name"
  type        = string
}

variable "location" {
  description = "Google Cloud Storage bucket location"
  type        = string
}

variable "files" {
  description = "Map of files to upload to the storage bucket"
  type        = list(string)
}

variable "roles" {
  description = "roles"
  type = list(string)
}

variable "vnet_name" {
  description = "Google Cloud Storage bucket location"
  type        = string
}

variable "subnetwork" {
  description = "Google Cloud Storage bucket location"
  type        = string
}