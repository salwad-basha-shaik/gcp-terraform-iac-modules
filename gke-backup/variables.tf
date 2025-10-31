variable "cluster_name" { type = string }
variable "region" { type = string }
variable "project_id" { type = string }
variable "network" { type = string }
variable "subnetwork" { type = string }
variable "labels" { type = map(string) }
variable "resource_labels" { type = map(string) }
variable "platform" { type = string }
variable "environment" { type = string }

# variable "default_max_pods_per_node" {
#   description = "The default maximum number of pods per node in the cluster."
#   type        = number
#   default     = 32
# }

variable "disable_l4_lb_firewall_reconciliation" {
  description = "Whether to disable L4 load balancer firewall rule reconciliation."
  type        = bool
  default     = false
}

variable "enable_secret_manager" { type = bool }
variable "cluster_secondary_range_name" { type = string }
variable "services_secondary_range_name" { type = string }
variable "enable_private_nodes" { type = bool }
variable "enable_private_endpoint" { type = bool }
variable "master_ipv4_cidr_block" { type = string }
variable "enable_master_global_access" { type = bool }
variable "enable_authorized_networks" { type = bool }
variable "gcp_public_cidrs_access_enabled" { type = bool }

variable "authorized_networks_cidr_blocks" {
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  default = []
}

variable "release_channel" { type = string }
# variable "datapath_provider" { type = string }
variable "enable_gateway_api" { type = bool }
variable "gateway_api_channel" { type = string }
variable "enable_network_policy" { type = bool }
variable "monitoring_components" { type = list(string) }
# variable "enable_managed_prometheus" { type = bool }
variable "enable_advanced_datapath_observability" { type = bool }
variable "advanced_datapath_observability_enable_metrics" { type = bool }
variable "advanced_datapath_observability_enable_relay" { type = bool }
variable "logging_components" { type = list(string) }
variable "binary_authorization_mode" { type = string }
variable "enable_google_groups_rbac" { type = bool }
variable "google_groups_security_group" { type = string }
variable "enable_database_encryption" { type = bool }
variable "database_encryption_key" { type = string }
variable "enable_security_posture" { type = bool }
variable "security_posture_mode" { type = string }
variable "security_posture_vulnerability_mode" { type = string }
variable "enable_maintenance_policy" { type = bool }
variable "service_account_email" { type = string }
  

variable "maintenance_recurring_window" {
  type = object({
    start_time = string
    end_time   = string
    recurrence = string
  })
  default = null
}

variable "enable_notification_config" { type = bool }
variable "notification_pubsub_enabled" { type = bool }
variable "notification_pubsub_topic" { type = string }

variable "enable_autopilot" {
  description = "Set to true for Autopilot, false for Standard"
  type        = bool
  default     = false
}

variable "node_pools" {
  description = "Node pool definitions for Standard clusters"
  type = list(object({
    name         = string
    node_count   = number
    machine_type = string
    preemptible  = optional(bool)
    auto_upgrade = optional(bool)
    service_account = optional(string)
  }))
  default = []
}

variable "node_pool_auto_config" {
  description = "Node pool auto-configuration for the cluster. Includes resource manager tags, kubelet config, network tags, and Linux node config."
  type = object({
    resource_manager_tags = optional(map(string))
    node_kubelet_config = optional(object({
      insecure_kubelet_readonly_port_enabled = optional(bool)
    }))
    network_tags = optional(object({
      tags = optional(list(string))
    }))
  })
  default = null
}

# variable "gateways" {
#   description = "List of Gateway API resources"
#   type = list(object({
#     name             = string
#     namespace        = string
#     gatewayClassName = string
#     static_ip_name   = string
#     listeners        = list(object({
#       name     = string
#       protocol = string
#       port     = number
#     }))
#   }))
# }
