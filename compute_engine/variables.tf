variable "project_id" {
  type = string
}

variable "region" {
  type = string
}

variable "zone" {
  type = string
}

variable "instance_name" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "labels" {
  type    = map(string)
  default = {}
}

variable "boot_disk" {
  type = object({
    image = string
    type  = string
    size  = number
  })
}

variable "boot_disk_delete" {
  type    = bool
  default = true
}

variable "attached_disks" {
  type = list(object({
    name        = string
    size        = number
    options     = optional(object({
      type               = string
      mode               = string
      deletion_protection = optional(bool)
    }))
    source_type = string
    source      = optional(string)
  }))
  default = []
}

variable "attached_disk_defaults" {
  description = "Default options for attached disks"
  type = object({
    type                = string
    mode                = string
    deletion_protection = bool
  })
  default = {
    type                = "pd-standard"
    mode                = "READ_WRITE"
    deletion_protection = false
  }
}

variable "network_interfaces" {
  description = "List of network interfaces"
  type = list(object({
    network    = string
    subnetwork = string
    addresses  = optional(object({ internal = string }))
    nat        = optional(bool, false)
  }))
}

variable "network_interface_options" {
  description = "Default options for network interfaces"
  type        = map(object({ no_external_ip = bool }))
  default     = {}
}

variable "confidential_compute" {
  type    = bool
  default = false
}

variable "can_ip_forward" {
  type    = bool
  default = false
}

variable "enable_display" {
  type    = bool
  default = false
}

variable "min_cpu_platform" {
  type    = string
  default = null
}

variable "shielded_config" {
  type = object({
    enable_secure_boot          = bool
    enable_vtpm                 = bool
    enable_integrity_monitoring = bool
  })
  default = null
}

variable "options" {
  description = "Global instance options for VM"
  type = object({
    deletion_protection = bool
    preemptible         = bool
  })
  default = {
    deletion_protection = false
    preemptible         = false
  }
}
