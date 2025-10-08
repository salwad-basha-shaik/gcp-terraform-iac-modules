variable "os_type" {
  description = "The operating system type of the compute instance."
  type        = string
  validation {
    condition     = var.os_type == "wn" || var.os_type == "lx" || var.os_type == "db" || var.os_type == "cs" || var.os_type == "ub"
    error_message = "Invalid os_type. Supported values are: 'wn' (Windows), 'lx' (RHEL), 'db' (Debian), 'cs' (CentOS), 'ub' (Ubuntu)."
  }
}

variable "instance_name" {
  description = "The name of the compute instance."
  type        = string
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
    disk_type = string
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
        d.disk_type == null
        ||
        contains(["image", "snapshot", "attach"], coalesce(d.disk_type, "1"))
      )
    ]) == length(var.attached_disks)
    error_message = "Disk type must be one of 'image', 'snapshot', 'attach', null."
  }
}

variable "boot_disk" {
  description = "Boot disk properties."
  type = object({
    image  = optional(string)
    source = optional(string)
    size             = number
    type             = string
  })
  default = {
    image            = "projects/gcp-admin-proj/global/images/eqx-cis1-rhel85-image-v1-1"
    type             = "pd-ssd"
    size             = 100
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
  default     = ""
}

variable "enable_display" {
  description = "Enable virtual display on the instances."
  type        = bool
  default     = false
}


variable "instance_type" {
  description = "Instance type."
  type        = string
}

variable "labels" {
  description = "Labels."
  type        = map(string)
}

variable "min_cpu_platform" {
  description = "Minimum CPU platform."
  type        = string
  default     = null
}


variable "network_interfaces" {
  description = "Network interfaces configuration."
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
}



variable "service_account_scopes" {
  description = "Scopes applied to service account."
  type        = list(string)
}

#variable "shielded_config" {
 # description = "Shielded VM configuration of the instances."
#  type = object({
 #   enable_secure_boot          = bool
  #  enable_vtpm                 = bool
  #  enable_integrity_monitoring = bool
 # })
 # default = {
 #   enable_secure_boot          = false
  #  enable_vtpm                 = true
  #  enable_integrity_monitoring = true
  #}
#}

variable "shielded_config" {
  description = "Shielded VM configuration of the instances."
  type = object({
    enable_secure_boot          = optional(bool)
    enable_vtpm                 = optional(bool)
    enable_integrity_monitoring = optional(bool)
   })
  default = null
 }

variable "region" {
  description = "Compute region."
  type        = string
}

variable "zone" {
  description = "Compute zone."
  type        = string
}

variable "resource_manager_tags" {
  description = "Resource manager tags."
  type        = map(string)
  default     = {}
}

variable "hostname" {
  description = "Instance FQDN name."
  type        = string
  default     = null
}

variable "key_revocation_action_type" {
  description = "Action to take when guest OS key is revoked"
  type        = string
  default     = null
}

variable "reservation_affinity_type" {
  description = "Optional reservation affinity type: ANY_RESERVATION, NO_RESERVATION, or SPECIFIC_RESERVATION."
  type        = string
  default     = null
  validation {
    condition     = var.reservation_affinity_type == null || contains(["ANY_RESERVATION", "NO_RESERVATION", "SPECIFIC_RESERVATION"], var.reservation_affinity_type)
    error_message = "If set, must be ANY_RESERVATION, NO_RESERVATION, or SPECIFIC_RESERVATION."
  }
}


variable "accelerators" {
  description = "List of guest accelerators attached to the instance."
  type = list(object({
    count = number
    type  = string
  }))
  default = []
}

variable "metadata" {
  description = "Metadata key-value pairs for the VM instance"
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags to apply to the VM instance"
  type        = list(string)
  default     = []
}

variable "on_host_maintenance" {
  description = "Defines the maintenance behavior for the instance. Valid values are 'MIGRATE' or 'TERMINATE'."
  type        = string
  default     = "MIGRATE"
  validation {
    condition     = var.on_host_maintenance == null || contains(["MIGRATE", "TERMINATE"], var.on_host_maintenance)
    error_message = "on_host_maintenance must be either 'MIGRATE', 'TERMINATE', or null."
  }
}
