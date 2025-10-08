variable "project_id" {
  description = "GCP project ID where the ALB will be created"
  type        = string
}

variable "name" {
  description = "Name prefix for ALB resources"
  type        = string
}

variable "ip_address_name" {
  description = "Optional global IP address name to reserve or use"
  type        = string
  default     = null
}

variable "http_to_https_redirect" {
  description = "Enable HTTP frontend that redirects to HTTPS"
  type        = bool
  default     = true
}

variable "ssl_certificate_path" {
  description = "Certificate Manager certificate resource ID for HTTPS"
  type        = string
}

variable "backend_groups" {
  description = "List of backend instance groups with balancing settings"
  type = list(object({
    group_self_link : string
    balancing_mode  : optional(string, "UTILIZATION")
    capacity_scaler : optional(number, 1.0)
    max_utilization : optional(number, 0.8)
  }))
}

variable "backend_port" {
  description = "Port number on which backend services are listening"
  type        = number
}

variable "health_check_request_path" {
  description = "HTTP request path used for health checks"
  type        = string
  default     = "/"
}
