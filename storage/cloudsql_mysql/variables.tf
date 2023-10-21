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

variable "user_labels" {
  description = "user_labels"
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
  type        = map(object({
    name  = string
    value = any
  }))
}
