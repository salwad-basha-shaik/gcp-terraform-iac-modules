variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "bindings" {
  description = "IAM bindings in the format [{role = ..., members = [...], condition = {title, description, expression}}, ...]. The condition block is optional. If not specified, it will be omitted."
  type = list(object({
    role    = string
    members = list(string)
    condition = optional(object({
      title       = string
      description = string
      expression  = string
    }), null)
  }))
  default = []
}