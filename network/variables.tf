#-------------------------------#
#   ENVIRONMENT SPECIFICATION   #
#-------------------------------#
# GCP variables

# Project id
variable "project_id" {
  type = string
}

variable "location" {
  type        = string
  default     = "ASIA"
  description = "location of resources"
}

variable "region" {
  type        = string
  default     = "us-west1"
  description = "Region of resources"
}


variable "vpcs" {
  type    = string
  description = "VPC Name"
  default = ""
}

variable "subnets" {
  type = list(object({
    vpc_name    = string
    subnet_name = string
    private_ip_google_access   = optional(string, "false")
    enable_flow_logs           = optional(bool, true)
    cidr_block  = string
    secondary_ip_ranges = list(object({
      range_name    = string
      ip_cidr_range = string
    }))
  }))
}


variable "routes" {
  type = list(object({
    vpc_name          = string
    description       = string
    route_name        = string
    dest_range        = string
    next_hop_ip       = string
    next_hop_instance = string
    next_hop_gateway  = bool
    priority          = string
  }))
  default = [
    {
      vpc_name          = ""
      description       = ""
      route_name        = ""
      dest_range        = ""
      next_hop_ip       = ""
      next_hop_instance = ""
      next_hop_gateway  = false
      priority          = 0
    }
  ]
}

variable "internal_ips" {
  type = list(object({
    vpc_name    = string
    subnet_name = string
    ip_name     = string
    ip_address  = string
  }))
  default = [
    {
      vpc_name    = ""
      subnet_name = ""
      ip_name     = ""
      ip_address  = ""
    }
  ]
}

variable "firewall_rules" {
  type = list(object({
    vpc_name      = string
    firewall_name = string
    direction     = string
    allow = object({
      protocol = string
      ports    = list(string)
    })
    source_ranges = list(string)
    target_tags   = list(string)
  }))
  default = [
        {
      vpc_name      = ""
      firewall_name = ""
      direction     = ""
      allow = {
        protocol = ""
        ports    = [""]
      }
      source_ranges = [""]
      target_tags   = [""]
    }
  ]
}
