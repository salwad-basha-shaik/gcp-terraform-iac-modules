
variable "platform" {
  description = "The platform on which the compute resources are running."
  validation {
    condition     = length(var.platform) >= 4 && length(var.platform) < 6
    error_message = "The platform must have a length of 2 or more characters and less than 6 characters."
  }
}

variable "os_type" {
  description = "The operating system type of the compute instance."
  validation {
    condition     = var.os_type == "wn" || var.os_type == "lx" || var.os_type == "db" || var.os_type == "cs" || var.os_type == "ub"
    error_message = "Invalid os_type. Supported values are: 'wn' (Windows), 'lx' (RHEL), 'db' (Debian), 'cs' (CentOS), 'ub' (Ubuntu)."
  }
}

variable "application" {
  description = "The name of the application associated with the compute instance."
  validation {
    condition     = length(var.application) > 3 && length(var.application) < 6
    error_message = "The application name must have a length of more than 3 characters and less than 6 characters."
  }
}

variable "environment" {
  description = "The environment (e.g., development, production) of the compute instance."
  validation {
    condition     = var.environment == "d" || var.environment == "u" || var.environment == "p"
    error_message = "The environment name must have a length of up to 4 characters."
  }
}

variable "attached_disk_defaults" {
  description = "Defaults for attached disks options."
  type = object({
    mode         = string
    replica_zone = string
    type         = string
  })
  default = {
    auto_delete  = true
    mode         = "READ_WRITE"
    replica_zone = null
    type         = "pd-balanced"
  }
}


variable "attached_disks" {
  description = "Additional disks, if options is null defaults will be used in its place. Source type is one of 'image' (zonal disks in vms and template), 'snapshot' (vm), 'existing', and null."
  type = list(object({
    name        = string
    size        = string
    source      = string
    source_type = string
    options = object({
      mode         = string
      replica_zone = string
      type         = string
    })
  }))
  default = []
  validation {
    condition = length([
      for d in var.attached_disks : d if(
        d.source_type == null
        ||
        contains(["image", "snapshot", "attach"], coalesce(d.source_type, "1"))
      )
    ]) == length(var.attached_disks)
    error_message = "Source type must be one of 'image', 'snapshot', 'attach', null."
  }
}

variable "boot_disk" {
  description = "Boot disk properties."
  type = object({
    image = string
    size  = number
    type  = string
  })
  default = {
    image = ""
    type  = "pd-balanced"
    size  = 50
  }
}

variable "boot_disk_delete" {
  description = "Auto delete boot disk."
  type        = bool
  default     = true
}

variable "can_ip_forward" {
  description = "Enable IP forwarding."
  type        = bool
  default     = false
}

variable "confidential_compute" {
  description = "Enable Confidential Compute for these instances."
  type        = bool
  default     = false
}

variable "description" {
  description = "Description of a Compute Instance."
  type        = string
  default     = "Managed by the compute-vm Terraform module."
}
variable "enable_display" {
  description = "Enable virtual display on the instances."
  type        = bool
  default     = false
}


variable "hostname" {
  description = "Instance FQDN name."
  type        = string
  default     = null
}

variable "instance_type" {
  description = "Instance type."
  type        = string
  default     = "e2-standard-4"
}

variable "labels" {
  description = "A set of key/value label pairs to assign to the project."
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
    product = string
    product_line = string
  })
  validation {
    condition = contains(keys(var.labels), "costcenter")  && contains(keys(var.labels), "department") && contains(keys(var.labels), "projectcode") && contains(keys(var.labels), "projectname") && contains(keys(var.labels), "environment") && contains(keys(var.labels), "application") && contains(keys(var.labels), "application-role") && contains(keys(var.labels), "cloud-service-name") && contains(keys(var.labels), "data-classification") && contains(keys(var.labels), "data-owner") && contains(keys(var.labels), "deployment-date") && contains(keys(var.labels), "software-version") && contains(keys(var.labels), "owner") && contains(keys(var.labels), "product") && contains(keys(var.labels), "product_line")
    error_message = "Labels must include  'costcenter', 'department', 'projectname', 'projectcode', 'environment', 'application', 'application-role', 'cloud-service-name', 'data-classification', 'data-owner', 'deployment-date', 'software-version' 'product' and 'product_line'."
  }
}

variable "min_cpu_platform" {
  description = "Minimum CPU platform."
  type        = string
  default     = null
}

variable "network_interface_options" {
  description = "Network interfaces extended options. The key is the index of the inteface to configure. The value is an object with alias_ips and nic_type. Set alias_ips or nic_type to null if you need only one of them."
  type = map(object({
    alias_ips = map(string)
    nic_type  = string
  }))
  default = {}
}

variable "network_interfaces" {
  description = "Network interfaces configuration. Use self links for Shared VPC, set addresses to null if not needed."
  type = list(object({
    nat        = bool
    network    = string
    subnetwork = string
    addresses = object({
      internal = string
      external = string
    })
  }))
}

variable "options" {
  description = "Instance options."
  type = object({
    allow_stopping_for_update = bool
    deletion_protection       = bool
    preemptible               = bool
  })
  default = {
    allow_stopping_for_update = true
    deletion_protection       = false
    preemptible               = false
  }
}

variable "project_id" {
  description = "Project id."
  type        = string
  validation {
    condition     = length(var.project_id) > 0
    error_message = "Error: 'project_id' must be provided."
  }
}

variable "scratch_disks" {
  description = "Scratch disks configuration."
  type = object({
    count     = number
    interface = string
  })
  default = {
    count     = 0
    interface = "NVME"
  }
}

variable "service_account_email" {
  description = "Service account email. Unused if service account is auto-created."
  type        = string
  default     = ""
}


# scopes and scope aliases list
# https://cloud.google.com/sdk/gcloud/reference/compute/instances/create#--scopes
variable "service_account_scopes" {
  description = "Scopes applied to service account."
  type        = list(string)
  default     = []
}

variable "shielded_config" {
  description = "Shielded VM configuration of the instances."
  type = object({
    enable_secure_boot          = bool
    enable_vtpm                 = bool
    enable_integrity_monitoring = bool
  })
  default = null
}

variable "region" {
  description = "Compute region."
  type        = string
  validation {
    condition     = var.region != ""
    error_message = "Error: 'region' must be a non-empty string."
  }
}

variable "zone" {
  description = "Compute zone."
  type        = string
  validation {
    condition     = var.zone != ""
    error_message = "Error: 'zone' must be a non-empty string."
  }
}
