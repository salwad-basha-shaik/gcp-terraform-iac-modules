variable "project_id" {
  description = "Google Cloud project ID"
  type        = string
}

variable "service_account_id" {
  description = "Service Account ID"
  type        = string
}

variable "service_account_display_name" {
  description = "Service Account Display Name"
  type        = string
}

variable "service_name" {
  description = "Name of the Google App Engine service"
  type        = string
}

variable "runtime_name" {
  description = "Runtime name for the App Engine version"
  type        = string
}

variable "deployment_jar_name" {
  description = "Name of the deployment JAR file"
  type        = string
}

variable "bucket_name" {
  description = "Name of the Google Cloud Storage bucket"
  type        = string
}

variable "object_name" {
  description = "Name of the object in the Google Cloud Storage bucket"
  type        = string
}

variable "object_source" {
  description = "Path to the source file for the Google Cloud Storage object"
  type        = string
}

variable "autoscaling_max_total_instances" {
  description = "Maximum total instances for automatic scaling"
  type        = number
}

variable "autoscaling_min_total_instances" {
  description = "Minimum total instances for automatic scaling"
  type        = number
}

variable "region" {
  description = "Location/region for the Google Cloud Storage bucket"
  type        = string
}

variable "app_yaml_path" {
  description = "Path of the Yaml"
  type        = string
}