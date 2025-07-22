# modules/gcp_monitoring_alert_policy/variables.tf

variable "project_id" {
  description = "The ID of the GCP project where the alert policies will be created."
  type        = string
}

variable "monitoring_alert_policies" {
  description = "A map of alert policy definitions."
  type = map(object({
    display_name = string
    combiner     = string
    conditions = list(object({
      display_name    = string
      filter_template = string # Renamed to filter_template here
      duration        = string
      comparison      = string
      threshold       = number
      aggregations = optional(list(object({
        alignment_period   = string
        per_series_aligner = string
        group_by_fields    = optional(list(string), null)
      })), [])
      trigger = optional(list(object({
        count   = optional(number, null)
        percent = optional(number, null)
      })), [])
    }))
    documentation = optional(list(object({
      content   = string
      mime_type = optional(string, "text/markdown")
    })), [])
    enabled               = optional(bool, true)
    notification_channels = list(string)
  }))
  default = {}
}

# Add your labels validation here for this module as well,
# if this module will also be run as a Terragrunt root.
variable "labels" {
  description = "A set of key/value label pairs to assign to the alert policies (if supported)."
  type        = map(string)
  default     = {}

  # If this module is also a Terragrunt root, include locals.tf and validation:
  # validation {
  #   condition     = length(var.labels) == 0 && length(local.mandatory_labels_keys) > 0 ? false : alltrue([for label_key in local.mandatory_labels_keys : contains(keys(var.labels), label_key)])
  #   error_message = "Labels for the alert policies must include all of the following: ${join(", ", local.mandatory_labels_keys)}. Please ensure all mandatory labels are provided."
  # }
}

# This is needed if you are running this module independently
# variable "mandatory_labels_keys" {
#   description = "A list of label keys that are mandatory for this resource, passed from the root."
#   type        = list(string)
# }

variable "mandatory_labels_keys" {
  description = "A list of label keys that are mandatory for this resource, passed from the parent module."
  type        = list(string)
  default     = [] # Provide a default to make it optional if not always passed
}