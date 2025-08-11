variable "secret_id" {
  description = "The ID of the secret."
  type        = string
}

variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "replication" {
  description = "Replication configuration for the secret."
  type        = any
}

variable "labels" {
  description = "Labels to organize the secret."
  type        = map(string)
  default     = {}
}

variable "iam_bindings" {
  description = "IAM bindings for the secret."
  type = list(object({
    role    = string
    members = list(string)
  }))
  default = []
}

variable "rotation" {
  description = "Rotation policy for the secret."
  type = object({
    rotation_period    = string
    next_rotation_time = string
  })
  default = null
}

variable "notifications" {
  description = "Pub/Sub topics for secret notifications."
  type = object({
    pubsub_topics = list(string)
  })
  default = null
}

variable "expiration" {
  description = "Expiration configuration."
  type = object({
    expire_time = string
  })
  default = null
}

variable "delayed_destroy" {
  description = "Delayed destruction duration for secret versions."
  type = object({
    duration = string
  })
  default = null
}

variable "tags" {
  description = "Tags for the secret."
  type        = map(string)
  default     = {}
}

variable "annotations" {
  description = "Annotations for the secret."
  type        = map(string)
  default     = {}
}