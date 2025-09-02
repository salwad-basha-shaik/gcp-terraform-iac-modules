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

variable "encryption_key" {
  description = "Default encryption key to apply to the dataset. Defaults to null (Google-managed)."
  type        = string
  default     = null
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

variable "access_roles" {
  type = list(object({
    role          = string
    user_by_email = optional(string)
    group_by_email = optional(string)
    domain        = optional(string)
    special_group = optional(string)
  }))
  default     = []
  description = "List of IAM role assignments for the dataset. Each object specifies a role and one type of member (user_by_email, group_by_email, domain, or special_group)."
}

variable "authorized_views" {
  type = list(object({
    project_id = string
    dataset_id = string
    table_id   = string
  }))
  default     = []
  description = "List of authorized views to grant access to the dataset. Each object specifies the project_id, dataset_id, and table_id (view ID) of the view to authorize."
}

variable "authorized_datasets" {
  type = list(object({
    project_id   = string
    dataset_id   = string
    target_types = optional(list(string)) # <-- Add this line
  }))
  default     = []
  description = "List of datasets to be authorized. Views within these datasets are granted access to the tables in this dataset."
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

