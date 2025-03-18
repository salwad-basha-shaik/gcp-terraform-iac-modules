variable "projects" {
  type = map(object({
    notification_channels = list(string)
  }))
  description = "Map of projects with their notification channels"
}


variable "policies" {
  type = map(object({
    alertStrategy        = object({
      autoClose          = string
      notificationPrompts = list(string)
    })
    combiner             = string
    conditions           = list(object({
      conditionThreshold = optional(object({
        aggregations          = list(object({
          alignmentPeriod    = string
          perSeriesAligner   = string
          crossSeriesReducer = optional(string)
          groupByFields      = optional(list(string))
        }))
        comparison            = string
        duration              = string
        evaluationMissingData = optional(string)
        filter                = string
        thresholdValue        = number
        trigger               = object({
          count = number
        })
      }))
      conditionAbsent    = optional(object({
        aggregations          = list(object({
          alignmentPeriod    = string
          perSeriesAligner   = string
          crossSeriesReducer = optional(string)
          groupByFields      = optional(list(string))
        }))
        duration              = string
        filter                = string
        trigger               = object({
          count = number
        })
      }))
      displayName          = string
    }))
    displayName          = string
    documentation        = object({
      content  = optional(string)
      mimeType = optional(string)
      subject  = string
    })
    enabled              = bool
    notificationChannels = list(string)
    severity             = string
  }))
  description = "Map of the actual alert configs"
  default = {
  "Helix_Monitoring_Policy_GKE_1" : {
    "alertStrategy" : {
      "autoClose" : "1800s",
      "notificationPrompts" : [
        "OPENED"
      ]
    },
    "combiner" : "OR",
    "conditions" : [
      {
        "conditionThreshold" : {
          "aggregations" : [
            {
              "alignmentPeriod" : "300s",
              "perSeriesAligner" : "ALIGN_COUNT"
            }
          ],
          "comparison" : "COMPARISON_GT",
          "duration" : "0s",
          "filter" : "resource.type = \"k8s_node\" AND resource.labels.cluster_name = starts_with(\"helix\") AND metric.type = \"kubernetes.io/node/cpu/allocatable_utilization\"",
          "thresholdValue" : 1,
          "trigger" : {
            "count" : 1
          }
        },
        "displayName" : "Kubernetes Node - CPU allocatable utilization"
      },
      {
        "conditionThreshold" : {
          "aggregations" : [
            {
              "alignmentPeriod" : "300s",
              "perSeriesAligner" : "ALIGN_RATE"
            }
          ],
          "comparison" : "COMPARISON_GT",
          "duration" : "0s",
          "filter" : "resource.type = \"k8s_node\" AND resource.labels.cluster_name = starts_with(\"helix\") AND metric.type = \"kubernetes.io/node/cpu/core_usage_time\"",
          "thresholdValue" : 80,
          "trigger" : {
            "count" : 1
          }
        },
        "displayName" : "Kubernetes Node - CPU usage time"
      },
      {
        "conditionThreshold" : {
          "aggregations" : [
            {
              "alignmentPeriod" : "300s",
              "perSeriesAligner" : "ALIGN_MEAN"
            }
          ],
          "comparison" : "COMPARISON_LT",
          "duration" : "0s",
          "filter" : "resource.type = \"k8s_node\" AND resource.labels.cluster_name = starts_with(\"helix\") AND metric.type = \"kubernetes.io/node/ephemeral_storage/used_bytes\"",
          "thresholdValue" : 1000000000,
          "trigger" : {
            "count" : 1
          }
        },
        "displayName" : "Kubernetes Node - Ephemeral storage usage"
      },
      {
        "conditionThreshold" : {
          "aggregations" : [
            {
              "alignmentPeriod" : "300s",
              "perSeriesAligner" : "ALIGN_COUNT"
            }
          ],
          "comparison" : "COMPARISON_LT",
          "duration" : "0s",
          "filter" : "resource.type = \"k8s_node\" AND resource.labels.cluster_name = starts_with(\"helix\") AND metric.type = \"kubernetes.io/node/ephemeral_storage/inodes_free\"",
          "thresholdValue" : 1000000,
          "trigger" : {
            "count" : 1
          }
        },
        "displayName" : "Kubernetes Node - Free inodes"
      },
      {
        "conditionAbsent": {
          "aggregations": [
            {
              "alignmentPeriod": "300s",
              "perSeriesAligner": "ALIGN_COUNT"
            }
          ],
          "duration": "300s",
          "filter": "resource.type = \"k8s_node\" AND resource.labels.cluster_name = starts_with(\"helix\") AND metric.type = \"kubernetes.io/node/cpu/allocatable_utilization\"",
          "trigger": {
            "count": 1
          }
        },
        "displayName": "Kubernetes Node - CPU allocatable utilization absent condition"
      }
    ],
    "displayName" : "Helix_Monitoring_Policy_GKE_1",
    "documentation" : {
      "content" : " ",
      "mimeType" : "text/markdown",
      "subject" : "Helix_Monitoring_Policy_GKE_1"
    },
    "enabled" : true,
    "notificationChannels" : [],
    "severity" : "WARNING"
  },
  "Helix_Monitoring_Policy_GKE_2" : {
    "alertStrategy" : {
      "autoClose" : "1800s",
      "notificationPrompts" : [
        "OPENED"
      ]
    },
    "combiner" : "OR",
    "conditions" : [
      {
        "conditionThreshold" : {
          "aggregations" : [
            {
              "alignmentPeriod" : "300s",
              "perSeriesAligner" : "ALIGN_MEAN"
            }
          ],
          "comparison" : "COMPARISON_LT",
          "duration" : "0s",
          "filter" : "resource.type = \"k8s_node\" AND resource.labels.cluster_name = starts_with(\"helix\") AND metric.type = \"kubernetes.io/node/memory/allocatable_bytes\"",
          "thresholdValue" : 1000000000,
          "trigger" : {
            "count" : 1
          }
        },
        "displayName" : "Kubernetes Node - Allocatable memory"
      },
      {
        "conditionThreshold" : {
          "aggregations" : [
            {
              "alignmentPeriod" : "300s",
              "perSeriesAligner" : "ALIGN_MEAN"
            }
          ],
          "comparison" : "COMPARISON_GT",
          "duration" : "0s",
          "filter" : "resource.type = \"k8s_node\" AND resource.labels.cluster_name = starts_with(\"helix\") AND metric.type = \"kubernetes.io/node/memory/allocatable_utilization\"",
          "thresholdValue" : 1,
          "trigger" : {
            "count" : 1
          }
        },
        "displayName" : "Kubernetes Node - Memory allocatable utilization"
      },
      {
        "conditionThreshold" : {
          "aggregations" : [
            {
              "alignmentPeriod" : "300s",
              "perSeriesAligner" : "ALIGN_RATE"
            }
          ],
          "comparison" : "COMPARISON_GT",
          "duration" : "0s",
          "filter" : "resource.type = \"k8s_container\" AND resource.labels.cluster_name = starts_with(\"helix\") AND metric.type = \"kubernetes.io/container/restart_count\"",
          "thresholdValue" : 2,
          "trigger" : {
            "count" : 1
          }
        },
        "displayName" : "Kubernetes Container - Restart count"
      }
    ],
    "displayName" : "Helix_Monitoring_Policy_GKE_2",
    "documentation" : {
      "content" : " ",
      "mimeType" : "text/markdown",
      "subject" : "Helix_Monitoring_Policy_GKE_2"
    },
    "enabled" : true,
    "notificationChannels" : [],
    "severity" : "WARNING"
  },
  "Helix_Monitoring_Policy_Dataflow_Streaming_Job_Failure_Alert" : {
    "alertStrategy" : {
      "autoClose" : "1800s",
      "notificationPrompts" : [
        "OPENED"
      ]
    },
    "combiner" : "OR",
    "conditions" : [
      {
        "conditionThreshold" : {
          "aggregations" : [
            {
              "alignmentPeriod" : "600s",
              "perSeriesAligner" : "ALIGN_DELTA"
            }
          ],
          "comparison" : "COMPARISON_GT",
          "duration" : "300s",
          "evaluationMissingData" : "EVALUATION_MISSING_DATA_INACTIVE",
          "filter" : "resource.type = \"dataflow_job\" AND metric.type = \"logging.googleapis.com/user/dataflow_streaming_error_count\"",
          "thresholdValue" : 10,
          "trigger" : {
            "count" : 1
          }
        },
        "displayName" : "Dataflow Job - logging/user/dataflow_streaming_error_count"
      }
    ],
    "displayName" : "Helix_Monitoring_Policy_Dataflow_Streaming_Job_Failure_Alert",
    "documentation" : {
      "subject" : "Helix_Monitoring: Dataflow Job Failure - Dataflow"
    },
    "enabled" : true,
    "notificationChannels" : [],
    "severity" : "WARNING"
  }
}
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
