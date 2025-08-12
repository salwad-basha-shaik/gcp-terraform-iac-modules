# GCP variables

variable "project_id" {
  type        = string
  description = "Project id"
}

variable "region" {
  type        = string
  default     = "asia-southeast1"
  description = "Region of resources"
}

variable "zone" {
  type        = string
  description = "zones"
}

variable "instance_name" {
  type        = string
  description = "Name of the compute instance"  
}

variable "vm" {
  description = "Network interfaces configuration. Use self links for Shared VPC, set addresses to null if not needed."
  type = list(object({
    labels        = object({
      application = string
      owner = string
      environment = string
      costcenter   = string
      platform   = string
      #department   = string
      #projectname  = string
     # projectcode  = string
     # application  = string
      #application-role = string
      cloud-service-name = string
      data-classification = string
     # data-owner  = string
     # deployment-date = string
     # software-version = string
      management = string
      team-dl = string
      ritm = string
    })
    platform = string
    os_type = string
    application = string
    environment = string
    instance_type = string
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
