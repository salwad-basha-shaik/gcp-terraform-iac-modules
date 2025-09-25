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

variable "enable_master_authorized_networks" {
  description = "Whether to enable master authorized networks."
  type        = bool
  default     = true
}

variable "master_authorized_networks" {
  description = "List of master authorized networks."
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  default = []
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

variable "create_service_account" {
  description = "Whether to create a new service account for the cluster."
  type        = bool
  default     = false
}

variable "service_account_email" {
  description = "The email of an existing service account to use for the cluster. If not provided and create_service_account is false, the default Compute Engine service account will be used."
  type        = string
  default     = null
}

variable "service_account_roles" {
  description = "List of IAM roles to assign to the created service account (only used when create_service_account is true)."
  type        = list(string)
  default     = [
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
    "roles/monitoring.viewer",
    "roles/stackdriver.resourceMetadata.writer"
  ]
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
