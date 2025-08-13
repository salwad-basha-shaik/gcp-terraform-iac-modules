variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "bindings" {
  description = "IAM bindings in the format [{role = ..., members = [...]}, ...]"
  type = list(object({
    role    = string
    members = list(string)
  }))
}