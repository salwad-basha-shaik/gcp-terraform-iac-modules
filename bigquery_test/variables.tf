variable "project_id" {
  type        = string
  description = "GCP project ID"
}

variable "dataset_id" {
  type        = string
  description = "BigQuery dataset ID"
}

variable "location" {
  type        = string
  description = "Dataset location"
}

variable "labels" {
  type        = map(string)
  description = "Dataset labels"
  default     = {}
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