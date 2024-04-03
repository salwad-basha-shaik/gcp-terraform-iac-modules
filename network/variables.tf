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
  default     = "asia-southeast1"
  description = "Region of resources"
}


variable "vpcs" {
  type    = string
  description = "VPC Name"
  default = "default_vpc_name"
}

variable "subnets" {
  type = list(object({
    vpc_name    = string
    subnet_name = string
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
      vpc_name          = "default"
      description       = "default"
      route_name        = "default"
      dest_range        = "default"
      next_hop_ip       = "default"
      next_hop_instance = "default"
      next_hop_gateway  = false
      priority          = "default"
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
      vpc_name    = "default"
      subnet_name = "default"
      ip_name     = "default"
      ip_address  = "default"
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
      vpc_name      = "default"
      firewall_name = "default"
      direction     = "default"
      allow = {
        protocol = "default"
        ports    = ["default"]
      }
      source_ranges = ["default"]
      target_tags   = ["default"]
    }
  ]
}