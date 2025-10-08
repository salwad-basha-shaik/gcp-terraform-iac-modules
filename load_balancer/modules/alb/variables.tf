variable "project_id" {
  type = string
}

variable "name" {
  type = string
}

variable "ip_address_name" {
  type    = string
  default = null
}

variable "http_to_https_redirect" {
  type    = bool
  default = true
}

variable "ssl_certificate_path" {
  type = string
}

variable "backend_groups" {
  description = "Zonal instance group self_links and balancing settings"
  type = list(object({
    group_self_link : string
    balancing_mode : optional(string, "UTILIZATION")
    capacity_scaler : optional(number, 1.0)
    max_utilization : optional(number, 0.8)
  }))
}

variable "backend_port" {
  type = number
}

variable "health_check_request_path" {
  type    = string
  default = "/"
}
