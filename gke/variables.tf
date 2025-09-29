# --------------------------------------------------------------
# Required Variables (Following Project Standards)
# --------------------------------------------------------------

variable "platform" {
  description = "Name of the platform to which the cluster belongs. Used in cluster naming."
  type        = string
}

variable "environment" {
  description = "Environment for the cluster (e.g., dev, sit, uat, prod). Used in cluster naming."
  type        = string
  validation {
    condition     = contains(["dev", "sit", "uat", "prod"], var.environment)
    error_message = "Environment must be one of: dev, sit, uat, prod."
  }
}

variable "project_id" {
  description = "The GCP project ID where the cluster will be created."
  type        = string
}

variable "cluster_name" {
  description = "The name of the GKE Autopilot cluster."
  type        = string
}

variable "region" {
  description = "The location (region) for the GKE cluster."
  type        = string
}

# --------------------------------------------------------------
# Network Configuration Variables
# --------------------------------------------------------------

variable "network" {
  description = "The VPC network to host the cluster in (full resource path)."
  type        = string
}

variable "subnetwork" {
  description = "The subnetwork to host the cluster in (full resource path)."
  type        = string
}

variable "cluster_secondary_range_name" {
  description = "The name of the secondary subnet range to use for pods."
  type        = string
}

variable "services_secondary_range_name" {
  description = "The name of the secondary subnet range to use for services."
  type        = string
}

# --------------------------------------------------------------
# Private Cluster Configuration
# --------------------------------------------------------------

variable "enable_private_nodes" {
  description = "Whether nodes have internal IP addresses only."
  type        = bool
  default     = true
}

variable "enable_private_endpoint" {
  description = "Whether the master's internal IP address is used as the cluster endpoint."
  type        = bool
  default     = true
}

variable "master_ipv4_cidr_block" {
  description = "The IP range in CIDR notation to use for the hosted master network. If not specified, GKE will automatically assign one."
  type        = string
  default     = null
}

variable "enable_master_global_access" {
  description = "Whether the cluster master is accessible globally or only within the same region as the private nodes."
  type        = bool
  default     = false
}

# Master Authorized Networks Configuration
variable "enable_authorized_networks" {
  description = "Whether to enable master authorized networks."
  type        = bool
  default     = false
}

variable "enable_master_authorized_networks" {
  description = "Whether to enable master authorized networks."
  type        = bool
  default     = true
}

variable "gcp_public_cidrs_access_enabled" {
  description = "Whether to enable access to the master endpoint from Google Cloud public IP addresses."
  type        = bool
  default     = false
}

variable "authorized_networks_cidr_blocks" {
  description = "List of master authorized networks."
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  default = []
}

# --------------------------------------------------------------
# Network Configuration
# --------------------------------------------------------------

variable "datapath_provider" {
  description = "The desired datapath provider for the cluster."
  type        = string
  default     = "ADVANCED_DATAPATH"
  validation {
    condition     = contains(["LEGACY_DATAPATH", "ADVANCED_DATAPATH"], var.datapath_provider)
    error_message = "Datapath provider must be either LEGACY_DATAPATH or ADVANCED_DATAPATH."
  }
}

variable "enable_gateway_api" {
  description = "Whether to enable the Gateway API."
  type        = bool
  default     = true
}

variable "gateway_api_channel" {
  description = "The Gateway API release channel."
  type        = string
  default     = "CHANNEL_STANDARD"
  validation {
    condition     = contains(["CHANNEL_DISABLED", "CHANNEL_EXPERIMENTAL", "CHANNEL_STANDARD"], var.gateway_api_channel)
    error_message = "Gateway API channel must be one of: CHANNEL_DISABLED, CHANNEL_EXPERIMENTAL, CHANNEL_STANDARD."
  }
}

variable "enable_intranode_visibility" {
  description = "Whether Intra-node visibility is enabled for this cluster."
  type        = bool
  default     = true
}

variable "enable_network_policy" {
  description = "Whether to enable network policy."
  type        = bool
  default     = false
}

# --------------------------------------------------------------
# Cluster Configuration
# --------------------------------------------------------------

variable "release_channel" {
  description = "The release channel for GKE cluster upgrades."
  type        = string
  default     = "STABLE"
  validation {
    condition     = contains(["RAPID", "REGULAR", "STABLE"], var.release_channel)
    error_message = "Release channel must be one of: RAPID, REGULAR, STABLE."
  }
}

variable "binary_authorization_mode" {
  description = "The binary authorization mode for the cluster."
  type        = string
  default     = "DISABLED"
  validation {
    condition     = contains(["DISABLED", "PROJECT_SINGLETON_POLICY_ENFORCE"], var.binary_authorization_mode)
    error_message = "Binary authorization mode must be DISABLED or PROJECT_SINGLETON_POLICY_ENFORCE."
  }
}

# --------------------------------------------------------------
# Monitoring and Observability
# --------------------------------------------------------------

variable "enable_cloud_trace" {
  description = "Whether to enable Cloud Trace for the cluster."
  type        = bool
  default     = true
}

variable "enable_managed_prometheus" {
  description = "Whether to enable managed Prometheus for the cluster."
  type        = bool
  default     = true
}

# Logging Configuration
variable "logging_components" {
  description = "List of logging components to enable."
  type        = list(string)
  default     = ["SYSTEM_COMPONENTS", "WORKLOADS"]
}

# Monitoring Configuration
variable "monitoring_components" {
  description = "List of monitoring components to enable."
  type        = list(string)
  default = [
    "SYSTEM_COMPONENTS",
    "STORAGE",
    "POD",
    "DEPLOYMENT",
    "STATEFULSET",
    "DAEMONSET",
    "HPA",
    "JOBSET",
    "CADVISOR",
    "KUBELET",
    "DCGM"
  ]
}

variable "enable_advanced_datapath_observability" {
  description = "Whether to enable advanced datapath observability."
  type        = bool
  default     = false
}

variable "advanced_datapath_observability_enable_metrics" {
  description = "Whether to enable metrics collection for advanced datapath observability."
  type        = bool
  default     = false
}

variable "advanced_datapath_observability_enable_relay" {
  description = "Whether to enable relay for advanced datapath observability."
  type        = bool
  default     = true
}

# Vertical Pod Autoscaling
variable "enable_vertical_pod_autoscaling" {
  description = "Whether to enable Vertical Pod Autoscaling."
  type        = bool
  default     = true
}

# Resource Labels
variable "resource_labels" {
  description = "Labels to apply to the cluster."
  type        = map(string)
  default     = {}
}

# Notification Configuration
variable "enable_notification_config" {
  description = "Whether to enable cluster notifications."
  type        = bool
  default     = false
}

variable "notification_pubsub_enabled" {
  description = "Whether to enable Pub/Sub notifications."
  type        = bool
  default     = false
}

variable "notification_pubsub_topic" {
  description = "The Pub/Sub topic for notifications."
  type        = string
  default     = ""
}

# --------------------------------------------------------------
# Labels (Following Project Standards)
# --------------------------------------------------------------

variable "labels" {
  description = "Label Key, Value pairs for the GKE cluster. Keys must not contain '_' or '@'; only hyphens, numbers, and strings allowed. Must include all mandatory labels."
  type        = map(string)
}

# --------------------------------------------------------------
# Service Mesh Configuration
# --------------------------------------------------------------

variable "enable_service_mesh" {
  description = "Whether to enable Service Mesh (Istio) on the cluster."
  type        = bool
  default     = false
}

# --------------------------------------------------------------
# Service Account Configuration
# --------------------------------------------------------------

variable "service_account_email" {
  description = "The email of an existing service account to use for the cluster. If not provided, the default Compute Engine service account will be used."
  type        = string
  default     = null
}

# --------------------------------------------------------------
# Security Configuration
# --------------------------------------------------------------

variable "enable_google_groups_rbac" {
  description = "Whether to enable Google Groups for RBAC."
  type        = bool
  default     = false
}

variable "google_groups_security_group" {
  description = "The Google Groups security group for RBAC. Required if enable_google_groups_rbac is true."
  type        = string
  default     = null
}

variable "enable_database_encryption" {
  description = "Whether to enable application-layer secrets encryption."
  type        = bool
  default     = false
}

variable "database_encryption_key" {
  description = "The Cloud KMS key to use for application-layer secrets encryption. Required if enable_database_encryption is true."
  type        = string
  default     = null
}

variable "enable_secret_manager" {
  description = "Whether to enable Secret Manager CSI driver."
  type        = bool
  default     = false
}

variable "enable_security_posture" {
  description = "Whether to enable Security Posture for the cluster."
  type        = bool
  default     = false
}

variable "security_posture_mode" {
  description = "The mode for Security Posture."
  type        = string
  default     = "BASIC"
  validation {
    condition     = contains(["DISABLED", "BASIC"], var.security_posture_mode)
    error_message = "Security posture mode must be DISABLED or BASIC."
  }
}

variable "security_posture_vulnerability_mode" {
  description = "The vulnerability mode for Security Posture."
  type        = string
  default     = "VULNERABILITY_BASIC"
  validation {
    condition     = contains(["VULNERABILITY_DISABLED", "VULNERABILITY_BASIC", "VULNERABILITY_ENTERPRISE"], var.security_posture_vulnerability_mode)
    error_message = "Security posture vulnerability mode must be VULNERABILITY_DISABLED, VULNERABILITY_BASIC, or VULNERABILITY_ENTERPRISE."
  }
}

# --------------------------------------------------------------
# Maintenance Window Configuration
# --------------------------------------------------------------

variable "enable_maintenance_window" {
  description = "Whether to enable a maintenance window for the cluster."
  type        = bool
  default     = false
}

variable "enable_maintenance_policy" {
  description = "Whether to enable a maintenance policy."
  type        = bool
  default     = false
}

variable "maintenance_window_start_time" {
  description = "Start time of the maintenance window in RFC3339 format (e.g., '2023-01-01T09:00:00Z'). Required if enable_maintenance_window is true."
  type        = string
  default     = null
}

variable "maintenance_window_end_time" {
  description = "End time of the maintenance window in RFC3339 format (e.g., '2023-01-01T13:00:00Z'). Required if enable_maintenance_window is true."
  type        = string
  default     = null
}

variable "maintenance_window_recurrence" {
  description = "The recurrence rule for the maintenance window (e.g., 'FREQ=WEEKLY;BYDAY=SA'). Required if enable_maintenance_window is true."
  type        = string
  default     = null
}

variable "maintenance_recurring_window" {
  description = "The recurring maintenance window configuration."
  type = object({
    start_time = string
    end_time   = string
    recurrence = string
  })
  default = null
}