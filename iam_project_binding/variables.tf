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
  description = "List of audit configs, each with a service and a list of audit_log_configs. Each object must include audit_log_configs, even if empty. If not provided, defaults to an empty list."
  type = list(object({
    service = string
    audit_log_configs = list(object({
      log_type = string
    }))
  }))
  default = [
    {
      service = "allServices"
      audit_log_configs = [
        { log_type = "DATA_READ" },
        { log_type = "DATA_WRITE" }
      ]
    },
    {
      service = "iam.googleapis.com"
      audit_log_configs = [
        { log_type = "ADMIN_READ" },
        { log_type = "DATA_WRITE" }
      ]
    }
  ]
}
