variable "instance_count" {
  description = "Number of instances"
  type = number
}

variable "platform" {
  description = "The platform on which the compute resources are running."
  validation {
    condition     = length(var.platform) >= 4 && length(var.platform) < 6
    error_message = "The platform must have a length of 2 or more characters and less than 6 characters."
  }
}

variable "os_type" {
  description = "The operating system type of the compute instance."
  validation {
    condition     = var.os_type == "wn" || var.os_type == "lx" || var.os_type == "db" || var.os_type == "cs" || var.os_type == "ub"
    error_message = "Invalid os_type. Supported values are: 'wn' (Windows), 'lx' (RHEL), 'db' (Debian), 'cs' (CentOS), 'ub' (Ubuntu)."
  }
}

variable "application" {
  description = "The name of the application associated with the compute instance."
  validation {
    condition     = length(var.application) > 3 && length(var.application) < 6
    error_message = "The application name must have a length of more than 3 characters and less than 6 characters."
  }
}

variable "environment" {
  description = "The environment (e.g., development, production) of the compute instance."
  validation {
    condition     = var.environment == "d" || var.environment == "u" || var.environment == "p"
    error_message = "The environment name must have a length of up to 4 characters."
  }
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
        d.source_type == null
        ||
        contains(["image", "snapshot", "attach"], coalesce(d.source_type, "1"))
      )
    ]) == length(var.attached_disks)
    error_message = "Source type must be one of 'image', 'snapshot', 'attach', null."
  }
}

variable "boot_disk" {
  description = "Boot disk properties."
  type = object({
    image = string
    size  = number
    type  = string
  })
  default = {
    image = "compute/imagesDetail/projects/gcp-admin-proj/global/images/eqx-gcp-oel-v8"
    type  = "pd-balanced"
    size  = 50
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
  default     = "Managed by the compute-vm Terraform module."
}
variable "enable_display" {
  description = "Enable virtual display on the instances."
  type        = bool
  default     = false
}

# variable "encryption" {
#   description = "Encryption options. Only one of kms_key_self_link and disk_encryption_key_raw may be set. If needed, you can specify to encrypt or not the boot disk."
#   type = object({
#     disk_encryption_key_raw = string
#     kms_key_self_link       = string
#   })
#   default = null
# }

variable "hostname" {
  description = "Instance FQDN name."
  type        = string
  default     = null
}

variable "instance_type" {
  description = "Instance type."
  type        = string
  default     = "e2-standard-4"
}

variable "labels" {
  description = "Instance labels."
  type        = map(string)
  default     = {}
}

variable "min_cpu_platform" {
  description = "Minimum CPU platform."
  type        = string
  default     = null
}

variable "network_interface_options" {
  description = "Network interfaces extended options. The key is the index of the inteface to configure. The value is an object with alias_ips and nic_type. Set alias_ips or nic_type to null if you need only one of them."
  type = map(object({
    alias_ips = map(string)
    nic_type  = string
  }))
  default = {}
}

variable "network_interfaces" {
  description = "Network interfaces configuration. Use self links for Shared VPC, set addresses to null if not needed."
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
  #default     = "capable-alcove-346110"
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
  default     = ""
}


# scopes and scope aliases list
# https://cloud.google.com/sdk/gcloud/reference/compute/instances/create#--scopes
variable "service_account_scopes" {
  description = "Scopes applied to service account."
  type        = list(string)
  default     = []
}

variable "shielded_config" {
  description = "Shielded VM configuration of the instances."
  type = object({
    enable_secure_boot          = bool
    enable_vtpm                 = bool
    enable_integrity_monitoring = bool
  })
  default = null
}

variable "mandatory_tags" {
  description = "Instance network tags for firewall rule targets."
  type        = object({
    application = string
    owner = string
    environment = string
  })
}

variable "tags" {
  description = "Instance network tags for firewall rule targets."
  type        = any
  }

variable "region" {
  description = "Compute region."
  type        = string
  #default     = "europe-west2"
  validation {
    condition     = var.region != ""
    error_message = "Error: 'region' must be a non-empty string."
  }
}

variable "zone" {
  description = "Compute zone."
  type        = string
  #default     = "europe-west2-a"
  validation {
    condition     = var.zone != ""
    error_message = "Error: 'zone' must be a non-empty string."
  }
}

variable "user" {
  description = "user for ssh"
  type        = string
  default     = "docker"
}

variable "publickey" {
  description = "publickey"
  type        = string
  default     = "docker_rsa.pub"
}

variable "privatekey" {
  description = "privatekey "
  type        = string
  default     = "docker_rsa"
}

variable "publickey_dir" {
  description = "publickey directory"
  type        = string
  default     = "../keys/docker_rsa.pub"
}