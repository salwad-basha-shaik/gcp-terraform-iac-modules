variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "bindings" {
  description = "IAM bindings in the format [{role = ..., members = [...], condition = {title, description?, expression}}, ...]. The condition block and description field are optional. If not specified, they will be null."
  type = list(object({
    role    = string
    members = list(string)
    condition = optional(object({
      title       = string
      description = optional(string, null)
      expression  = string
    }), null)
  }))
  default = []
}
