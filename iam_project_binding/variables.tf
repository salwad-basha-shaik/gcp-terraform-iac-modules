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

variable "audit_configs" {
  description = "Audit configs in the format [{service = ..., audit_log_configs = [{log_type = ..., exempted_members = [...]}, ...]}, ...]"
  type = list(object({
    service = string
    audit_log_configs = list(object({
      log_type         = string
      exempted_members = optional(list(string), null)
    }))
  }))
  default = []
}