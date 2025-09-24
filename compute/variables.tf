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
  default     = "gcphlxlxpoc4d-manual"
}

variable "application" {
  description = "The name of the application associated with the compute instance."
  type        = string
  default     = "poc18"
  validation {
    condition     = length(var.application) > 3 && length(var.application) < 9
    error_message = "The application name must have a length of more than 3 characters and less than 9 characters."
  }
}

variable "environment" {
  description = "The environment (e.g., development, production) of the compute instance."
  type        = string
  default     = "poc"
}

variable "attached_disk_defaults" {
  description = "Defaults for attached disks options."
  type = object({
    mode         = string
    replica_zone = string
    type         = string
  })
  default = {
    mode         = "READ_WRITE"
    replica_zone = null
    type         = "pd-balanced"
  }
}

variable "attached_disks" {
  description = "Additional disks, if options is null defaults will be used in its place. Source type is one of 'image', 'snapshot', 'attach', or null."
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
        d.source_type == null ||
        contains(["image", "snapshot", "attach"], coalesce(d.source_type, "1"))
      )
    ]) == length(var.attached_disks)
    error_message = "Source type must be one of 'image', 'snapshot', 'attach', or null."
  }
}

variable "boot_disk" {
  description = "Boot disk properties."
  type = object({
    image            = string
    size             = number
    type             = string
    #resource_policies = list(string)
  })
  default = {
    image            = "projects/gcp-admin-proj/global/images/eqx-cis1-rhel85-image-v1-1"
    type             = "pd-ssd"
    size             = 100
    #resource_policies = ["projects/ccoe-poc-admin/regions/us-west1/resourcePolicies/default-schedule-1"]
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

variable "hostname" {
  description = "Instance FQDN name."
  type        = string
  default     = null
}

variable "instance_type" {
  description = "Instance type."
  type        = string
  default     = "e2-small"
}

variable "labels" {
  description = "Labels."
  type        = map(string)
  default     = {
    application                = "ccoe"
    data-classification        = "internal"
    department                 = "cloud"
    owner                      = "vnarayanan-equinix-com"
    team-email                 = "global-it-cloudops-equinix-com"
    cloud-service-name         = "gcp"
    management                 = "equinix_managed"
    ritm                       = "ritm1379247"
    team-dl                    = "global-it-gcp-cloudops"
    costcenter                 = "607"
    domain                     = "gcp"
    environment                = "poc"
    goog-ops-agent-policy      = "v2-x86-template-1-4-0"
    goog-terraform-provisioned = "true"
    iac-config-file            = "gcphlxlxpoc4d-yaml"
    iac-module-name            = "compute"
    platform                   = "gcp"
    subdomain                  = "ccoe"
  }
}

variable "min_cpu_platform" {
  description = "Minimum CPU platform."
  type        = string
  default     = null
}

variable "network_interface_options" {
  description = "Network interfaces extended options."
  type = map(object({
    alias_ips = map(string)
    nic_type  = string
  }))
  default = {}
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
  default = [
    {
      nat        = false
      network    = "projects/nonprod-shared-l2/global/networks/eqx-nonprod"
      subnetwork = "projects/nonprod-shared-l2/regions/us-west1/subnetworks/helix-dev-us-west1-eqx-nonprod-subnet-compute"
      addresses  = null
    }
  ]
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
  default     = "718042718837-compute@developer.gserviceaccount.com"
}

variable "service_account_scopes" {
  description = "Scopes applied to service account."
  type        = list(string)
  default     = [
    "https://www.googleapis.com/auth/devstorage.read_only",
    "https://www.googleapis.com/auth/logging.write",
    "https://www.googleapis.com/auth/monitoring.write",
    "https://www.googleapis.com/auth/service.management.readonly",
    "https://www.googleapis.com/auth/servicecontrol",
    "https://www.googleapis.com/auth/trace.append"
  ]
}

variable "shielded_config" {
  description = "Shielded VM configuration of the instances."
  type = object({
    enable_secure_boot          = bool
    enable_vtpm                 = bool
    enable_integrity_monitoring = bool
    key_revocation_action_type  = string
  })
  default = {
    enable_secure_boot          = false
    enable_vtpm                 = true
    enable_integrity_monitoring = true
    key_revocation_action_type  = "NONE"
  }
}

variable "region" {
  description = "Compute region."
  type        = string
  default     = "us-west1"
  validation {
    condition     = var.region != ""
    error_message = "Error: 'region' must be a non-empty string."
  }
}

variable "zone" {
  description = "Compute zone."
  type        = string
  default     = "us-west1-b"
  validation {
    condition     = var.zone != ""
    error_message = "Error: 'zone' must be a non-empty string."
  }
}

variable "resource_manager_tags" {
  description = "Resource manager tags."
  type        = map(string)
  default     = {}
}