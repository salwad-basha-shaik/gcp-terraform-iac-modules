variable "project_id" {
  type        = string
  description = "Project ID"
}

variable "zone" {
  type        = string
  description = "Zone (e.g. asia-southeast1-b)"
}

variable "instance_type" {
  type        = string
  description = "Machine type (e.g. e2-medium)"
}

variable "boot_image" {
  type        = string
  description = "Boot image (e.g. debian-cloud/debian-11)"
}

variable "boot_disk_size_gb" {
  type        = number
  default     = 20
  description = "Boot disk size in GB"
}

variable "boot_disk_type" {
  type        = string
  default     = "pd-balanced"
  description = "Boot disk type"
}

variable "network" {
  type        = string
  description = "VPC network name"
}

variable "subnetwork" {
  type        = string
  description = "Subnetwork name"
}

variable "application" {
  type        = string
  description = "Application name for VM naming"
}

variable "environment" {
  type        = string
  description = "Environment (e.g. dev, staging, prod)"
}

variable "labels" {
  type        = map(string)
  default     = {}
  description = "Labels for the VM"
}

variable "tags" {
  type        = list(string)
  default     = []
  description = "Network tags"
}
