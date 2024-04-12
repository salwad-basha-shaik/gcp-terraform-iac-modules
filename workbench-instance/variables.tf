variable "instance_name" {
  description = "Name of the Google Workbench instance."
  type        = string
}

variable "instance_location" {
  description = "Location of the Google Workbench instance."
  type        = string
  default     = "us-west1-b"
}

variable "machine_type" {
  description = "The Notebook Instance's machine type"
  type        = string
  default     = "e2-standard-4"
}

variable "accelerator_type" {
  description = "Type of accelerator. Possible values are ACCELERATOR_TYPE_UNSPECIFIED, NVIDIA_TESLA_K80, NVIDIA_TESLA_P100, NVIDIA_TESLA_V100, NVIDIA_TESLA_P4, NVIDIA_TESLA_T4, NVIDIA_TESLA_T4_VWS, NVIDIA_TESLA_P100_VWS, NVIDIA_TESLA_P4_VWS, NVIDIA_TESLA_A100, TPU_V2, and TPU_V3"
  type        = string
  default     = "ACCELERATOR_TYPE_UNSPECIFIED"
}

variable "accelerator_core_count" {
  description = "Count cores of accelerator."
  type        = number
  default     = 1
}

variable "disable_public_ip" {
  description = "Whether to disable the public IP for the Google Workbench instance."
  type        = bool
  default     = true
}

variable "service_account_email" {
  type        = string
  description = "Service account email for the notebook instance"
}

variable "boot_disk_type" {
  description = "Boot disk type for notebook instances. Possible values are DISK_TYPE_UNSPECIFIED, PD_STANDARD, PD_SSD and PD_BALANCED"
  type        = string
  default     = "PD_SSD"
}

variable "boot_disk_size_gb" {
  description = "The size of the boot disk in GB attached to notebook instances, up to a maximum of 64 TB. The minimum recommended value is 100GB."
  type        = number
  default     = 150
}

variable "data_disk_size_gb" {
  description = "The size of the data disk in GB attached to notebook instances, up to a maximum of 64 TB. You can choose the size of the data disk based on how big your notebooks and data are."
  type        = number
  default     = 100
}

variable "data_disk_type" {
  description = "data disk type for notebook instances. Possible values are DISK_TYPE_UNSPECIFIED, PD_STANDARD, PD_SSD and PD_BALANCED"
  type        = string
  default     = "PD_SSD"
}

variable "network" {
  description = "Network for the Google Workbench instance."
  type        = string
}

variable "subnet" {
  description = "Subnet for the Google Workbench instance."
  type        = string
}

variable "enable_ip_forwarding" {
  description = "Whether to enable IP forwarding for the Google Workbench instance."
  type        = bool
  default     = false
}

variable "disable_proxy_access" {
  description = "Whether to disable proxy access for the Google Workbench instance."
  type        = bool
  default     = false
}

variable "project_id" {
  description = "The ID of the project to create the Workbench instance in."
  type        = string
}

variable "instance_owners" {
  description = "List of instance owners for the Google Workbench instance."
  type        = list(string)
  default     = null
}

variable "labels" {
  description = "Labels for the Google Workbench instance."
    type        = object({
    costcenter   = string
    department   = string
    projectname  = string
    projectcode  = string
    environment  = string
    application  = string
    application-role = string
    cloud-service-name = string
    data-classification = string
    data-owner  = string
    deployment-date = string
    software-version = string
    owner = string
  })
  validation {
    condition = contains(keys(var.labels), "costcenter")  && contains(keys(var.labels), "department") && contains(keys(var.labels), "projectcode") && contains(keys(var.labels), "projectname") && contains(keys(var.labels), "environment") && contains(keys(var.labels), "application") && contains(keys(var.labels), "application-role") && contains(keys(var.labels), "cloud-service-name") && contains(keys(var.labels), "data-classification") && contains(keys(var.labels), "data-owner") && contains(keys(var.labels), "deployment-date") && contains(keys(var.labels), "software-version") && contains(keys(var.labels), "owner") && contains(keys(var.labels), "product") && contains(keys(var.labels), "product_line")
    error_message = "Labels must include  'costcenter', 'department', 'projectname', 'projectcode', 'environment', 'application', 'application-role', 'cloud-service-name', 'data-classification', 'data-owner', 'deployment-date', 'software-version', 'product' and 'product_line' ."
  }
}

variable "tags" {
  description = "List of Compute Engine tags to add to Google Workbench instance."
  type        = list(string)
  default     = null
}

variable "metadata" {
  description = "Custom metadata to apply to this instance."
  type        = map(string)
  default = null
}
