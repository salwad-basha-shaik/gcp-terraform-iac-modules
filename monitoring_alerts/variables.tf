variable "project" {
  type        = string
  description = "Project ID to create the alerts in"
}

#variable "policies" {
#  type        = any
#  description = "List of the actual alert configs"
#}


variable "policies" {
  type = list(object({
    name        = string
    displayName = string
    documentation = object({
      content   = string
      mimeType  = string
      subject   = string
    })
    userLabels = map(string)  # Assuming user is a map of strings
    conditions = list(object({
      name        = string
      displayName = string
      conditionThreshold = object({
        aggregations = list(object({
          alignmentPeriod     = string
          perSeriesAligner    = string
          crossSeriesReducer  = optional(string)  # Optional if not always present
        }))
        comparison              = string
        duration                = string
        filter                  = string
        thresholdValue         = number
        trigger                = object({
          count   = number
          percent = optional(number)  # Optional if not always present
        })
      })
    }))
    alertStrategy = object({
      autoClose = string
      # Add other fields as necessary
    })
    combiner = string
    enabled  = bool
    notificationChannels = list(string)
    creationRecord = object({
      mutateTime = string
      mutatedBy  = string
    })
    mutationRecord = object({
      mutateTime = string
      mutatedBy  = string
    })
    severity = string
  }))
  description = "List of the actual alert configs"
}


variable "default_user_labels" {
  type        = map(any)
  description = "User labels to be set for __all__ alerts"
  default     = {}
}

variable "fallback_notification_channels" {
  type        = list(any)
  description = "List of 'display names' or 'id' for NCs to be set for all alerts that don't provide 'notificaiton_channels'"
  default     = []
}

variable "notification_channel_ids" {
  type        = map(string)
  description = "Enables you to provide the the NCs 'display name' instead of 'id', { nc_display_name: nc_id  } or output from tf-module-gcp-notification-channels"
  default     = {}
}
