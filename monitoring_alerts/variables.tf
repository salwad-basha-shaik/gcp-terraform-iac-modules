variable "projects" {
  type = map(object({
    notification_channels = list(string)
  }))
  description = "Map of projects with their notification channels"
}


variable "policies" {
  type = map(object({
    alertStrategy      = object({
      autoClose          = string
      notificationPrompts = list(string)
    })
    combiner           = string
    conditions         = list(object({
      conditionThreshold = optional(object({
        aggregations          = list(object({
          alignmentPeriod = string
          perSeriesAligner = string
          crossSeriesReducer = optional(string)
          groupByFields = optional(list(string))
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
      conditionAbsent = optional(object({
        aggregations = list(object({
          alignmentPeriod = string
          perSeriesAligner = string
          crossSeriesReducer = optional(string)
          groupByFields = optional(list(string))
        }))
        duration = string
        filter = string
        trigger = object({
          count = number
        })
      }))
      displayName         = string
    }))
    displayName        = string
    documentation      = object({
      content  = optional(string)
      mimeType = optional(string)
      subject  = string
    })
    enabled            = bool
    notificationChannels = list(string)
    severity           = string
  }))
  description = "Map of the actual alert configs"
  default= {
    "Helix_Monitoring_Policy_GKE_1": {
        "alertStrategy": {
            "autoClose": "1800s",
            "notificationPrompts": [
                "OPENED"
            ]
        },
        "combiner": "OR",
        "conditions": [
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "300s",
                            "perSeriesAligner": "ALIGN_COUNT"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"k8s_node\" AND resource.labels.cluster_name = starts_with(\"helix\") AND metric.type = \"kubernetes.io/node/cpu/allocatable_utilization\"",
                    "thresholdValue": 1,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Kubernetes Node - CPU allocatable utilization"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "300s",
                            "perSeriesAligner": "ALIGN_RATE"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"k8s_node\" AND resource.labels.cluster_name = starts_with(\"helix\") AND metric.type = \"kubernetes.io/node/cpu/core_usage_time\"",
                    "thresholdValue": 80,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Kubernetes Node - CPU usage time"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "300s",
                            "perSeriesAligner": "ALIGN_MEAN"
                        }
                    ],
                    "comparison": "COMPARISON_LT",
                    "duration": "0s",
                    "filter": "resource.type = \"k8s_node\" AND resource.labels.cluster_name = starts_with(\"helix\") AND metric.type = \"kubernetes.io/node/ephemeral_storage/used_bytes\"",
                    "thresholdValue": 1000000000,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Kubernetes Node - Ephemeral storage usage"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "300s",
                            "perSeriesAligner": "ALIGN_COUNT"
                        }
                    ],
                    "comparison": "COMPARISON_LT",
                    "duration": "0s",
                    "filter": "resource.type = \"k8s_node\" AND resource.labels.cluster_name = starts_with(\"helix\") AND metric.type = \"kubernetes.io/node/ephemeral_storage/inodes_free\"",
                    "thresholdValue": 1000000,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Kubernetes Node - Free inodes"
            }
        ],
        "displayName": "Helix_Monitoring_Policy_GKE_1",
        "documentation": {
            "content": " ",
            "mimeType": "text/markdown",
            "subject": "Helix_Monitoring_Policy_GKE_1"
        },
        "enabled": true,
        "notificationChannels": [],
        "severity": "WARNING"
    },
    "Helix_Monitoring_Policy_GKE_2": {
        "alertStrategy": {
            "autoClose": "1800s",
            "notificationPrompts": [
                "OPENED"
            ]
        },
        "combiner": "OR",
        "conditions": [
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "300s",
                            "perSeriesAligner": "ALIGN_MEAN"
                        }
                    ],
                    "comparison": "COMPARISON_LT",
                    "duration": "0s",
                    "filter": "resource.type = \"k8s_node\" AND resource.labels.cluster_name = starts_with(\"helix\") AND metric.type = \"kubernetes.io/node/memory/allocatable_bytes\"",
                    "thresholdValue": 1000000000,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Kubernetes Node - Allocatable memory"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "300s",
                            "perSeriesAligner": "ALIGN_MEAN"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"k8s_node\" AND resource.labels.cluster_name = starts_with(\"helix\") AND metric.type = \"kubernetes.io/node/memory/allocatable_utilization\"",
                    "thresholdValue": 1,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Kubernetes Node - Memory allocatable utilization"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "300s",
                            "perSeriesAligner": "ALIGN_RATE"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"k8s_container\" AND resource.labels.cluster_name = starts_with(\"helix\") AND metric.type = \"kubernetes.io/container/restart_count\"",
                    "thresholdValue": 2,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Kubernetes Container - Restart count"
            }
        ],
        "displayName": "Helix_Monitoring_Policy_GKE_2",
        "documentation": {
            "content": " ",
            "mimeType": "text/markdown",
            "subject": "Helix_Monitoring_Policy_GKE_2"
        },
        "enabled": true,
        "notificationChannels": [],
        "severity": "WARNING"
    },
    "Helix_Monitoring_Policy_Dataflow_Streaming_Job_Failure_Alert": {
        "alertStrategy": {
            "autoClose": "1800s",
            "notificationPrompts": [
                "OPENED"
            ]
        },
        "combiner": "OR",
        "conditions": [
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "600s",
                            "perSeriesAligner": "ALIGN_DELTA"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "300s",
                    "evaluationMissingData": "EVALUATION_MISSING_DATA_INACTIVE",
                    "filter": "resource.type = \"dataflow_job\" AND metric.type = \"logging.googleapis.com/user/dataflow_streaming_error_count\"",
                    "thresholdValue": 10,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Dataflow Job - logging/user/dataflow_streaming_error_count"
            }
        ],
        "displayName": "Helix_Monitoring_Policy_Dataflow_Streaming_Job_Failure_Alert",
        "documentation": {
            "subject": "Helix_Monitoring: Dataflow Job Failure - Dataflow"
        },
        "enabled": true,
        "notificationChannels": [],
        "severity": "WARNING"
    },
    "Helix_Monitoring_Policy_Cloud_Function": {
        "alertStrategy": {
            "autoClose": "1800s",
            "notificationPrompts": [
                "OPENED"
            ]
        },
        "combiner": "OR",
        "conditions": [
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "3600s",
                            "perSeriesAligner": "ALIGN_NEXT_OLDER"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"cloud_function\" AND metric.type = \"cloudfunctions.googleapis.com/function/instance_count\" AND metric.labels.state = \"idle\"",
                    "thresholdValue": 20,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Cloud Function - Instance Count (Idle)"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "1800s",
                            "perSeriesAligner": "ALIGN_MEAN"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "300s",
                    "filter": "resource.type = \"cloud_function\" AND metric.type = \"cloudfunctions.googleapis.com/function/active_instances\"",
                    "thresholdValue": 10,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Cloud Function - Active instances"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "1800s",
                            "perSeriesAligner": "ALIGN_DELTA"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"cloud_function\" AND metric.type = \"cloudfunctions.googleapis.com/function/network_egress\"",
                    "thresholdValue": 100000000,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Cloud Function - Network egress"
            }
        ],
        "displayName": "Helix_Monitoring_Policy_Cloud_Function",
        "documentation": {
            "content": "Helix Cloud Function monitoring policies",
            "mimeType": "text/markdown",
            "subject": "Helix_Monitoring_Policy_Cloud_Function"
        },
        "enabled": true,
        "notificationChannels": [],
        "severity": "WARNING"
    },
    "Helix_Monitoring_Policy_AppEngine": {
        "alertStrategy": {
            "autoClose": "1800s",
            "notificationPrompts": [
                "OPENED"
            ]
        },
        "combiner": "OR",
        "conditions": [
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "300s",
                            "perSeriesAligner": "ALIGN_COUNT"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"gae_app\" AND metric.type = \"appengine.googleapis.com/flex/connections/current\"",
                    "thresholdValue": 10,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "GAE Application - Connections"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "300s",
                            "perSeriesAligner": "ALIGN_MEAN"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"gae_app\" AND metric.type = \"appengine.googleapis.com/flex/cpu/utilization\"",
                    "thresholdValue": 0.8,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "GAE Application - CPU utilization"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "300s",
                            "crossSeriesReducer": "REDUCE_PERCENTILE_99",
                            "perSeriesAligner": "ALIGN_PERCENT_CHANGE"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"gae_app\" AND metric.type = \"appengine.googleapis.com/system/memory/usage\"",
                    "thresholdValue": 80,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "GAE Application - Memory usage"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "300s",
                            "perSeriesAligner": "ALIGN_COUNT"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"gae_instance\" AND metric.type = \"appengine.googleapis.com/flex/instance/connections/current\"",
                    "thresholdValue": 10,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "GAE Instance - Connections"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "300s",
                            "perSeriesAligner": "ALIGN_MEAN"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"gae_instance\" AND metric.type = \"appengine.googleapis.com/flex/instance/cpu/utilization\"",
                    "thresholdValue": 0.8,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "GAE Instance - CPU Utilization"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "300s",
                            "perSeriesAligner": "ALIGN_PERCENTILE_99"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"gae_app\" AND metric.type = \"appengine.googleapis.com/http/server/response_latencies\"",
                    "thresholdValue": 60000,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "GAE Application - Response latency"
            }
        ],
        "displayName": "Helix_Monitoring_Policy_AppEngine",
        "documentation": {
            "content": " ",
            "mimeType": "text/markdown",
            "subject": "Helix_Monitoring_Policy_AppEngine"
        },
        "enabled": true,
        "notificationChannels": [],
        "severity": "WARNING"
    },
    "Helix_Monitoring_Policy_BQ": {
        "alertStrategy": {
            "autoClose": "1800s",
            "notificationPrompts": [
                "OPENED"
            ]
        },
        "combiner": "OR",
        "conditions": [
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "900s",
                            "crossSeriesReducer": "REDUCE_PERCENTILE_99",
                            "groupByFields": [
                                "resource.label.project_id"
                            ],
                            "perSeriesAligner": "ALIGN_NEXT_OLDER"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"bigquery_project\" AND metric.type = \"bigquery.googleapis.com/query/execution_times\"",
                    "thresholdValue": 1800,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "BigQuery Project - Query execution times"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "300s",
                            "perSeriesAligner": "ALIGN_MEAN"
                        },
                        {
                            "alignmentPeriod": "300s",
                            "crossSeriesReducer": "REDUCE_MAX",
                            "groupByFields": [
                                "resource.label.project_id"
                            ],
                            "perSeriesAligner": "ALIGN_MAX"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"bigquery_project\" AND metric.type = \"bigquery.googleapis.com/slots/allocated\"",
                    "thresholdValue": 1000,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "BigQuery Project - Slots used by project, reservation, and job type"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "300s",
                            "perSeriesAligner": "ALIGN_MAX"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"global\" AND metric.type = \"bigquery.googleapis.com/query/scanned_bytes\"",
                    "thresholdValue": 3298534883328,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Global - Scanned bytes"
            }
        ],
        "displayName": "Helix_Monitoring_Policy_BQ",
        "documentation": {
            "subject": "Helix_Monitoring_Policy_BQ"
        },
        "enabled": true,
        "notificationChannels": [],
        "severity": "WARNING"
    },
    "Helix_Monitoring_Policy_GCE": {
        "alertStrategy": {
            "autoClose": "1800s",
            "notificationPrompts": [
                "OPENED"
            ]
        },
        "combiner": "OR",
        "conditions": [
            {
                "conditionAbsent": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "300s",
                            "perSeriesAligner": "ALIGN_MEAN"
                        }
                    ],
                    "duration": "300s",
                    "filter": "resource.type = \"gce_instance\" AND metric.type = \"compute.googleapis.com/instance/uptime\" AND metadata.user_labels.management = \"equinix_managed\"",
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "VM Instance - Uptime"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "900s",
                            "perSeriesAligner": "ALIGN_MEAN"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"gce_instance\" AND metric.type = \"compute.googleapis.com/instance/cpu/utilization\" AND metadata.user_labels.management = \"equinix_managed\"",
                    "thresholdValue": 0.8,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Helix VM Instance - CPU utilization"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "900s",
                            "perSeriesAligner": "ALIGN_MEAN"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "60s",
                    "filter": "resource.type = \"gce_instance\" AND metric.type = \"agent.googleapis.com/memory/percent_used\" AND metadata.user_labels.management = \"equinix_managed\"",
                    "thresholdValue": 90,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "VM Instance - Memory utilization"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "300s",
                            "perSeriesAligner": "ALIGN_MEAN"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"gce_instance\" AND metric.type = \"agent.googleapis.com/disk/percent_used\" AND metadata.user_labels.management = \"equinix_managed\"",
                    "thresholdValue": 80,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "VM Instance - Disk utilization"
            }
        ],
        "displayName": "Helix_Monitoring_Policy_GCE",
        "documentation": {
            "content": " ",
            "mimeType": "text/markdown",
            "subject": "Helix_Monitoring_Policy_GCE"
        },
        "enabled": true,
        "notificationChannels": [],
        "severity": "WARNING"
    },
    "Helix_Monitoring_Policy_Cloud_Composer_2": {
        "alertStrategy": {
            "autoClose": "1800s",
            "notificationPrompts": [
                "OPENED"
            ]
        },
        "combiner": "OR",
        "conditions": [
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "3600s",
                            "crossSeriesReducer": "REDUCE_MEAN",
                            "perSeriesAligner": "ALIGN_PERCENTILE_99"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"cloud_composer_environment\" AND metric.type = \"composer.googleapis.com/environment/api/request_latencies\"",
                    "thresholdValue": 500,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Cloud Composer Environment - API Latency"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "1800s",
                            "crossSeriesReducer": "REDUCE_MEAN",
                            "perSeriesAligner": "ALIGN_FRACTION_TRUE"
                        }
                    ],
                    "comparison": "COMPARISON_LT",
                    "duration": "0s",
                    "filter": "resource.type = \"cloud_composer_environment\" AND metric.type = \"composer.googleapis.com/environment/healthy\"",
                    "thresholdValue": 0.9,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Cloud Composer Environment - Healthy"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "300s",
                            "crossSeriesReducer": "REDUCE_MEAN",
                            "perSeriesAligner": "ALIGN_DELTA"
                        }
                    ],
                    "comparison": "COMPARISON_LT",
                    "duration": "0s",
                    "filter": "resource.type = \"cloud_composer_environment\" AND metric.type = \"composer.googleapis.com/environment/scheduler_heartbeat_count\"",
                    "thresholdValue": 60,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Cloud Composer Environment - Scheduler Heartbeats"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "3600s",
                            "perSeriesAligner": "ALIGN_DELTA"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"cloud_composer_environment\" AND metric.type = \"composer.googleapis.com/environment/scheduler/pod_eviction_count\"",
                    "thresholdValue": 5,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Cloud Composer Environment - Scheduler Pod Eviction Count"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "3600s",
                            "perSeriesAligner": "ALIGN_FRACTION_TRUE"
                        }
                    ],
                    "comparison": "COMPARISON_LT",
                    "duration": "0s",
                    "filter": "resource.type = \"cloud_composer_environment\" AND metric.type = \"composer.googleapis.com/environment/web_server/health\"",
                    "thresholdValue": 0.9,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Cloud Composer Environment - Web server health"
            }
        ],
        "displayName": "Helix_Monitoring_Policy_Cloud_Composer_2",
        "documentation": {
            "content": "Helix Cloud Composer monitoring policies - System metrics",
            "mimeType": "text/markdown",
            "subject": "Helix_Monitoring_Policy_Cloud_Composer_2"
        },
        "enabled": true,
        "notificationChannels": [],
        "severity": "WARNING"
    },
    "Helix_Monitoring_Policy_Dataflow": {
        "alertStrategy": {
            "autoClose": "1800s",
            "notificationPrompts": [
                "OPENED"
            ]
        },
        "combiner": "OR",
        "conditions": [
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "1800s",
                            "perSeriesAligner": "ALIGN_MAX"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"dataflow_job\" AND metric.type = \"dataflow.googleapis.com/job/current_num_vcpus\"",
                    "thresholdValue": 60,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Dataflow Job - Current number of vCPUs in use"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "1800s",
                            "perSeriesAligner": "ALIGN_MAX"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"dataflow_job\" AND metric.type = \"dataflow.googleapis.com/job/disk_space_capacity\"",
                    "thresholdValue": 1099511627776,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Dataflow Job - Disk Space Capacity"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "1800s",
                            "perSeriesAligner": "ALIGN_MAX"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"dataflow_job\" AND metric.type = \"dataflow.googleapis.com/job/memory_capacity\"",
                    "thresholdValue": 241591910400,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Dataflow Job - Memory Capacity"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "3600s",
                            "perSeriesAligner": "ALIGN_MAX"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"dataflow_job\" AND metric.type = \"logging.googleapis.com/user/dataflow_job_oom_line_count\"",
                    "thresholdValue": 5,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Dataflow Job - logging/user/dataflow_job_oom_line_count"
            },
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "300s",
                            "perSeriesAligner": "ALIGN_MEAN"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"dataflow_job\" AND metric.type = \"dataflow.googleapis.com/job/system_lag\"",
                    "thresholdValue": 3600,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Dataflow Job - System lag"
            }
        ],
        "displayName": "Helix_Monitoring_Policy_Dataflow",
        "documentation": {
            "content": "Dataflow Job monitoring policies ",
            "mimeType": "text/markdown",
            "subject": "Helix_Monitoring_Policy_Dataflow"
        },
        "enabled": true,
        "notificationChannels": [],
        "severity": "WARNING"
    },
    "Helix_Monitoring_Policy_Cloud_Composer_DAG_Run_Failed": {
        "alertStrategy": {
            "autoClose": "1800s",
            "notificationPrompts": [
                "OPENED"
            ]
        },
        "combiner": "OR",
        "conditions": [
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "120s",
                            "perSeriesAligner": "ALIGN_COUNT"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "900s",
                    "evaluationMissingData": "EVALUATION_MISSING_DATA_NO_OP",
                    "filter": "resource.type = \"cloud_composer_workflow\" AND metric.type = \"composer.googleapis.com/workflow/dag/run_duration\" AND metric.labels.status = \"failed\"",
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Cloud Composer Workflow - DAG run duration"
            }
        ],
        "displayName": "Helix_Monitoring_Policy_Cloud_Composer_DAG_Run_Failed",
        "documentation": {
            "content": "DAG run failure detected",
            "mimeType": "text/markdown",
            "subject": "Helix_Monitoring: Cloud_Composer_DAG_Run_Failed - DagId"
        },
        "enabled": true,
        "notificationChannels": [],
        "severity": "WARNING"
    },
    "Helix_Monitoring_Policy_PubSub": {
        "alertStrategy": {
            "autoClose": "1800s",
            "notificationPrompts": [
                "OPENED"
            ]
        },
        "combiner": "OR",
        "conditions": [
            {
                "conditionThreshold": {
                    "aggregations": [
                        {
                            "alignmentPeriod": "300s",
                            "perSeriesAligner": "ALIGN_PERCENTILE_99"
                        }
                    ],
                    "comparison": "COMPARISON_GT",
                    "duration": "0s",
                    "filter": "resource.type = \"pubsub_subscription\" AND metric.type = \"pubsub.googleapis.com/subscription/push_request_latencies\"",
                    "thresholdValue": 10000,
                    "trigger": {
                        "count": 1
                    }
                },
                "displayName": "Cloud Pub/Sub Subscription - Push latency"
            }
        ],
        "displayName": "Helix_Monitoring_Policy_PubSub",
        "documentation": {
            "content": " ",
            "mimeType": "text/markdown",
            "subject": "Helix_Monitoring_Policy_PubSub"
        },
        "enabled": true,
        "notificationChannels": [],
        "severity": "WARNING"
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
