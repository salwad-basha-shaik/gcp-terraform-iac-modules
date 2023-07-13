# GCP variables

variable "project_id" {
  type        = string
  description = "Project id"
}

# variable "mandatory_tags" {
#   description = "Mandatory labels for VM."
#   type        = object({
#     application = string
#     owner = string
#     environment = string
#   })
# }
  
# variable "tags" {
#   type        = any
#   description = "tags "
# }

variable "region" {
  type        = string
  default     = "asia-southeast1"
  description = "Region of resources"
}

variable "zone" {
  type        = string
  description = "zones"
}


variable "vm" {
  description = "Network interfaces configuration. Use self links for Shared VPC, set addresses to null if not needed."
  type = list(object({
    instance_count = number
    platform = string
    os_type = string
    application = string
    environment = string
    instance_type = string
    tags = any
    mandatory_tags        = object({
      application = string
      owner = string
      environment = string
    })
    user = string
    network_interfaces = list(object({
      nat        = bool
      network    = string
      subnetwork = string
      addresses = object({
        internal = string
        external = string
      })
    }))
    attached_disks = list(object({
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
    boot_disk = object({
      image = string
      size  = number
      type  = string
    })

  }))
}
