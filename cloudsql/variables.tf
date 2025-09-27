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

variable "vpc_id" {
  description = "The ID of the VPC network to use for the SQL instance."
}

variable "allocated_ip_range" {
  description = "The allocated IP range to use for the SQL instance. Optional: If not provided, a default or automatic allocation will be used depending on the resource."
  type        = string
  default     = null  
}

variable "labels" {
  description = "user labels"
  type        = map(string)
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

variable "binary_log_enable" {
  description = "binary_log_enable"
  default = true
  type = bool
}

#variable "database_flags" {
#  description = "A map of database flags with their names and values"
#  type        = list(object({
#    name  = string
#    value = any
#  }))
#}
