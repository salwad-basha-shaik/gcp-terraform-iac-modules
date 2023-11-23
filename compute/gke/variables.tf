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

variable "gke_cluster_initial_node_count" {
  description = "The initial number of nodes in the GKE cluster"
  type        = number
  default = null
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

variable "labels" {
  description = "Instance network tags for firewall rule targets."
  type        = map(string)
  validation {
    condition = contains(keys(var.labels), "costcenter")  && contains(keys(var.labels), "department") && contains(keys(var.labels), "projectcode") && contains(keys(var.labels), "projectname") && contains(keys(var.labels), "environment") && contains(keys(var.labels), "application") && contains(keys(var.labels), "application-role") && contains(keys(var.labels), "cloud-service-name") && contains(keys(var.labels), "data-classification") && contains(keys(var.labels), "data-owner") && contains(keys(var.labels), "deployment-date") && contains(keys(var.labels), "software-version")
    error_message = "Labels must include  'costcenter', 'department', 'projectname', 'projectcode', 'environment', 'application', 'application-role', 'cloud-service-name', 'data-classification', 'data-owner', 'deployment-date'and 'software-version' ."
  }
}

variable "master_authorized_networks" {
  type        = list(object({ cidr_block = string, display_name = string }))
  description = "List of master authorized networks. If none are provided, disallow external access (except the cluster node IPs, which GKE automatically whitelists)."
  default     = []
}

variable "recurring_window" {
  type = object({
    start_time = string
    end_time   = string
    recurrence = string
  })
  default = {
    end_time    = "2023-07-31"
    recurrence  = "daily"
    start_time  = "2023-07-01"    
  }
}

variable "cluster_maintenance_exclusions" {
  type = list(object({
    exclusion_name = string
    start_time     = string
    end_time       = string
    scope          = string
  }))
  default = []
  description = "List of maintenance exclusions for the GKE cluster."
  validation {
    condition     = length(var.cluster_maintenance_exclusions) <= 3
    error_message = "The maximum number of maintenance exclusions allowed is 3."
  }
}

variable "min_node_count" {
  description = "max_node_count"
  type        = number
  default = null
}

variable "max_node_count" {
  description = "max_node_count"
  type        = number
  default = null
}

variable "gke_cluster_node_pool_name" {
  description = "The name of the GKE node pool"
  type        = string
  default = null
}

variable "gke_cluster_machine_type" {
  description = "The machine type for the GKE nodes"
  type        = string
  default = null
}

variable "gke_cluster_disk_size_gb" {
  description = "The disk size in GB for the GKE nodes"
  type        = number
  default = null
}

variable "gke_cluster_service_account" {
  description = "The service account to associate with the GKE nodes"
  type        = string
  default = null
}

variable "gke_mode" {
  description = "The name of the GKE node pool"
  type        = string
}

# variable "deletion_protection" {
#   description = "Enables or disables deletion protection for the GKE cluster."
#   type        = bool
#   default     = false
# }