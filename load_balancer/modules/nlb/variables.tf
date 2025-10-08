variable "project_id" {
  type = string
}

variable "region" {
  type = string
}

variable "name" {
  type = string
}

# "EXTERNAL" or "INTERNAL"
variable "scheme" {
  type = string
  validation {
    condition     = contains(["EXTERNAL", "INTERNAL"], var.scheme)
    error_message = "scheme must be EXTERNAL or INTERNAL"
  }
}

# For INTERNAL scheme (Shared VPC is supported). Keep null for EXTERNAL.
variable "shared_vpc_network_self_link" {
  type    = string
  default = null
}

variable "shared_vpc_subnetwork_self_link" {
  type    = string
  default = null
}

# Health check settings
variable "hc_protocol" {
  type = string # "TCP" or "HTTP"
}

variable "hc_port" {
  type = number
}

# Explicit backends supplied by caller (instance groups or NEGs that are supported by L4).
# For NLBs, do not include capacity_scaler (not supported for non-managed L4 backends).
variable "backend_groups" {
  type = list(object({
    group_self_link : string
    balancing_mode  : optional(string, "CONNECTION")
  }))
  default = []
}

# Frontend (forwarding rules)
variable "forwarding_rules" {
  type = list(object({
    name       : string
    protocol   : string              # "TCP" or "UDP"
    # Use either 'ports' (list) or 'all_ports = true'. Do NOT use port_range for backend-service rules.
    ports      : optional(list(string))
    all_ports  : optional(bool, false)
    ip_address : optional(string)    # optional pre-reserved regional address self_link
  }))
}


# NEW: Support for a single VM backend (no MIG).
# The module will create a ZONAL UNMANAGED instance group containing this VM
# and attach that IG to the regional backend service.
variable "single_vm_backend" {
  description = "Optionally wrap one VM in an unmanaged instance group to use as NLB backend"
  type = object({
    enabled            = bool
    instance_self_link = optional(string) # projects/<proj>/zones/<zone>/instances/<vm>
    zone               = optional(string) # e.g. "us-west1-a"
    named_port         = optional(object({ name = string, port = number }))
  })
  default = {
    enabled            = false
    instance_self_link = null
    zone               = null
    named_port         = null
  }
}
