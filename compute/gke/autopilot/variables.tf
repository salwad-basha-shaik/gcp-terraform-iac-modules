variable "gke_cluster_name" {
  description = "The name of the GKE cluster"
  type        = string
}

variable "project_id" {
  description = "The ID of the Google Cloud project"
  type        = string
}

variable "region" {
  description = "The region of the GKE cluster"
  type        = string
}


variable "gke_cluster_vpc_name" {
  description = "The VPC network name for the GKE cluster"
  type        = string
}

variable "gke_cluster_subnet_name" {
  description = "The subnet name for the GKE cluster"
  type        = string
}

variable "cluster_secondary_range_name" {
  description = "The secondary range name for the cluster IP address range"
  type        = string
  default     = "ccoe-gke-pods"
}

variable "services_secondary_range_name" {
  description = "The secondary range name for the service IP address range"
  type        = string
  default     = "ccoe-gke-services"
}

variable "enable_private_endpoint" {
  description = "Whether to enable private endpoint for the GKE cluster"
  type        = bool
  default     = true
}

variable "enable_private_nodes" {
  description = "Whether to enable private nodes for the GKE cluster"
  type        = bool
  default     = true
}

variable "master_ipv4_cidr_block" {
  description = "The CIDR block for the master IP address range"
  type        = string
}


variable "master_cidr_blocks" {
  description = " CIDR blocks to allow incoming traffic from"
  type        = string
}


variable "resource_labels" {
  description = "The name of the GKE node pool"
  type        = map(string)
}

variable "recurring_window" {
  type = object({
    start_time = string
    end_time   = string
    recurrence = string
  })
}

variable "cluster_maintenance_exclusions" {
  type = list(object({
    exclusion_name = string
    start_time     = string
    end_time       = string
    scope          = string
  }))
  description = "List of maintenance exclusions for the GKE cluster."
  validation {
    condition     = length(var.cluster_maintenance_exclusions) <= 3
    error_message = "The maximum number of maintenance exclusions allowed is 3."
  }
}
