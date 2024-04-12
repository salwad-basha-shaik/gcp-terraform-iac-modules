variable "db_name" {
  description = "The name of the Google Cloud SQL database instance."
}

variable "project_id" {
  description = "The Google Cloud project ID where the SQL instance will be created."
}

variable "region" {
  description = "The GCP region where the SQL instance will be created."
}

variable "db_machine_type" {
  description = "The machine type for the SQL instance."
}

variable "vpc_name" {
  description = "The name of the VPC network to use for the SQL instance."
}

variable "labels" {
  description = "user labels"
  type        = map(string)
  validation {
    condition = contains(keys(var.labels), "costcenter")  && contains(keys(var.labels), "department") && contains(keys(var.labels), "projectcode") && contains(keys(var.labels), "projectname") && contains(keys(var.labels), "environment") && contains(keys(var.labels), "application") && contains(keys(var.labels), "application-role") && contains(keys(var.labels), "cloud-service-name") && contains(keys(var.labels), "data-classification") && contains(keys(var.labels), "data-owner") && contains(keys(var.labels), "deployment-date") && contains(keys(var.labels), "software-version") && contains(keys(var.labels), "product") && contains(keys(var.labels), "product_line")
    error_message = "Labels must include  'costcenter', 'department', 'projectname', 'projectcode', 'environment', 'application', 'application-role', 'cloud-service-name', 'data-classification', 'data-owner', 'deployment-date', 'software-version', 'product' and 'product_line' ."
  }
}

variable "database_version" {
  description = "database_version"
}

variable "deletion_protection" {
  description = "deletion_protection"
  type = bool
}

variable "availability_type" {
  description = "availability_type"
}

variable "database_flags" {
  description = "A map of database flags with their names and values"
  type        = list(object({
    name  = string
    value = any
  }))
}
