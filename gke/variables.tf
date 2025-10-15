variable "project_id" {
  description = "GCP project ID where the GKE cluster will be created."
  type        = string
}

variable "region" {
  description = "Region for the cluster."
  type        = string
}

variable "network" {
  description = "VPC network name."
  type        = string
}

variable "subnetwork" {
  description = "Subnetwork name."
  type        = string
}

variable "cluster_name" {
  description = "Name of the GKE cluster."
  type        = string
}

variable "location" {
  description = "Location (zone or region) for the cluster."
  type        = string
}

variable "gke_mode" {
  description = "GKE cluster mode: standard or autopilot."
  type        = string
  default     = "standard"
}

# Standard mode specific variables
variable "initial_node_count" {
  description = "Number of initial nodes (Standard only)."
  type        = number
  default     = 1
}

variable "machine_type" {
  description = "Machine type for the node pool."
  type        = string
  default     = "e2-micro"
}

variable "min_node_count" {
  description = "Minimum number of nodes in the node pool."
  type        = number
  default     = 1
}

variable "max_node_count" {
  description = "Maximum number of nodes in the node pool."
  type        = number
  default     = 1
}

variable "enable_private_nodes" {
  description = "Enable private nodes for the cluster."
  type        = bool
  default     = false
}

variable "enable_private_endpoint" {
  description = "Enable private endpoint for the cluster."
  type        = bool
  default     = false
}
