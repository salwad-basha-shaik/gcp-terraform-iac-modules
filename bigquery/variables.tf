variable "project_id" {
  description = "The ID of the project in which the BigQuery dataset will be created."
  type        = string
}

variable "dataset_id" {
  description = "The ID of the BigQuery dataset to be created."
  type        = string
}

variable "location" {
  description = "The location where the BigQuery dataset will be created."
  type        = string
  default     = "US"
}

variable "description" {
  description = "A description of the BigQuery dataset."
  type        = string
  default     = ""
}

variable "labels" {
  description = "A map of labels to assign to the BigQuery dataset."
  type        = map(string)
  default     = {}
}

variable "default_table_expiration_ms" {
  description = "The default table expiration time in milliseconds."
  type        = number
  default     = 3600000
}

variable "default_partition_expiration_ms" {
  description = "The default partition expiration time in milliseconds."
  type        = number
  default     = 604800000
}