variable "dataset_id" {
  description = "Unique ID for the dataset being provisioned."
  type        = string
}

variable "dataset_name" {
  description = "Friendly name for the dataset being provisioned."
  type        = string
  default     = null
}

variable "description" {
  description = "Dataset description."
  type        = string
  default     = null
}

variable "location" {
  description = "The regional location for the dataset only US and EU are allowed in module"
  type        = string
  default     = "US"
}

variable "delete_contents_on_destroy" {
  description = "(Optional) If set to true, delete all the tables in the dataset when destroying the resource; otherwise, destroying the resource will fail if tables are present."
  type        = bool
  default     = null
}

variable "deletion_protection" {
  description = "Whether or not to allow Terraform to destroy the instance. Unless this field is set to false in Terraform state, a terraform destroy or terraform apply that would delete the instance will fail"
  type        = bool
  default     = false
}


variable "project_id" {
  description = "Project where the dataset and table are created"
  type        = string
}

variable "labels" {
  description = "Instance network tags for firewall rule targets."
  type        = map(string)
}


variable "default_table_expiration_ms" {
  description = "TTL of tables using the dataset in MS"
  type        = number
  default     = null
}

variable "max_time_travel_hours" {
  description = "Defines the time travel window in hours"
  type        = number
  default     = null
}

variable "access_permissions" {
  type = list(object({
    role    = string
    members = list(string)
  }))
  description = "IAM roles and members for dataset access"
  default     = []
}

variable "authorized_views" {
  type = list(object({
    project_id = string
    dataset_id = string
    table_id   = string
  }))
  description = "Authorized views"
  default     = []
}

variable "authorized_datasets" {
  description = "List of datasets authorized to be accessed by this dataset"
  type = list(object({
    project_id   = string
    dataset_id   = string
    target_types = list(string)
  }))
  default = []
}


variable "default_partition_expiration_ms" {
  description = "The default partition expiration for all partitioned tables in the dataset, in MS"
  type        = number
  default     = null
}

variable "resource_tags" {
  description = "A map of resource tags to add to the dataset"
  type        = map(string)
  default     = {}
}

variable "storage_billing_model" {
  description = "Specifies the storage billing model for the dataset. Set this flag value to LOGICAL to use logical bytes for storage billing, or to PHYSICAL to use physical bytes instead. LOGICAL is the default if this flag isn't specified."
  type        = string
  default     = null

  validation {
    condition     = var.storage_billing_model == null || var.storage_billing_model == "LOGICAL" || var.storage_billing_model == "PHYSICAL"
    error_message = "storage_billing_model must be null, \"LOGICAL\" or \"PHYSICAL\"."
  }
}