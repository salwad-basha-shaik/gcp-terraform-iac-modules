variable "secret_id" {
  type        = string
  description = "Secret ID."
}

variable "environment" {
  description = "The environment in which the resource is deployed."
  type        = string
}

variable "platform" {
  description = "Name of the platform to which the project belongs. Used in project naming."
  type        = string
}

variable "project_id" {
  type        = string
  description = "GCP project ID"
}

variable "labels" {
  type        = map(string)
  description = "Labels for tags, annotations, and metadata."
}

variable "iam_bindings" {
  type = list(object({
    role    = string
    members = list(string)
  }))
  description = "IAM bindings for the secret."
}

variable "rotation_period" {
  type        = string
  default     = null
  description = "Secret rotation period, e.g., 604800s."
}

variable "next_rotation_time" {
  type        = string
  default     = null
  description = "Next rotation time (RFC3339 format)."
}

variable "pubsub_topics" {
  type        = list(string)
  default     = []
  description = "Pub/Sub topics for notifications."
}

variable "replication_type" {
  type        = string
  default     = "auto"
  description = "Replication type: auto or user_managed."
}

variable "user_managed_locations" {
  type        = list(string)
  default     = []
  description = "Locations for user-managed replication."
}