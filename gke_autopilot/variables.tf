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

variable "location" {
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
