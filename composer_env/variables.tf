variable "project_id" {
  description = "Project ID where Cloud Composer Environment is created."
  type        = string
}

variable "environment" {
  description = "Platform environment name, used to create unique composer environment name."
  type        = string
  validation {
      condition     = contains(["dev", "sit", "uat", "prod", "poc"], var.environment)
      error_message = "Invalid environment. Allowed environments are: dev, sit, uat, prod, poc"
    }
}

variable "composer_env_name" {
  description = "Name for the Cloud Composer Environment. Must start with 'helix-', contain '-composer-', and end with an alphabetic name followed by one or more digits (e.g., helix-platform-composer-poc02)."
  type        = string
  # validation {
  #   condition     = can(regex("^helix-[a-zA-Z0-9-]+-composer-[a-zA-Z]+[0-9]+$", var.composer_env_name))
  #   error_message = "composer_env_name must start with 'helix-', contain '-composer-', and end with an alphabetic name followed by one or more digits (e.g., helix-platform-composer-poc02)."
  # }
}

variable "cloud_composer_sa" {
  description = "Service Account for the Cloud Composer Environment."
  type        = string
}

variable "region" {
  description = "Region where the Cloud Composer Environment is created."
  type        = string
  default     = "us-west1"

  validation {
      condition     = contains(["us-west1"], var.region)
      error_message = "Invalid region. Allowed regions are: us-west1"
    }

}

variable "labels" {
  type        = map(string)
  validation {
    condition = alltrue([
      contains(keys(var.labels), "application"),
      contains(keys(var.labels), "owner")
      ])
      error_message = "The 'labels' map must include 'application', 'owner'."
    }
  description = "The resource labels (a map of key/value pairs) to be applied to the Cloud Composer."
  default     = {}
}

variable "tags" {
  description = "Tags applied to all nodes. Tags are used to identify valid sources or targets for network firewalls."
  type        = set(string)
  default     = []
}

variable "enable_ip_masq_agent" {
  description = "Deploys 'ip-masq-agent' daemon set in the GKE cluster and defines nonMasqueradeCIDRs equals to pod IP range so IP masquerading is used for all destination addresses, except between pods traffic."
  type        = bool
  default     = true
}

variable "network" {
  type        = string
  description = "The VPC network to host the composer cluster."
}

variable "network_project_id" {
  type        = string
  description = "The project ID of the shared VPC's host (for shared vpc support)"
  default     = ""
}

variable "subnetwork" {
  type        = string
  description = "The name of the subnetwork to host the composer cluster."
}

variable "subnetwork_region" {
  type        = string
  description = "The subnetwork region of the shared VPC's host (for shared vpc support)"
  default     = ""
}

variable "pod_ip_allocation_range_name" {
  description = "The name of the subnet secondary range, used to allocate IP addresses for the pods."
  type        = string
  default     = null
}

variable "service_ip_allocation_range_name" {
  type        = string
  description = "The name of the subnet secondary range, used to allocate IP addresses for the Services."
  default     = null
}

variable "airflow_config_overrides" {
  type        = map(string)
  description = "Airflow configuration properties to override. Property keys contain the section and property names, separated by a hyphen, for example \"core-dags_are_paused_at_creation\"."
  
  default = {
      smtp-smtp_ssl                   = "False"
      smtp-smtp_starttls              = "False"
      smtp-smtp_port                  = "25"
      smtp-smtp_retry_limit           = "5"
      smtp-smtp_host                  = "sv2maillb.corp.equinix.com"
      core-dag_file_processor_timeout = "3600"
      core-dagbag_import_timeout      = "3000"
      email-email_backend             = "airflow.utils.email.send_email_smtp"
      secrets-backend                 = "airflow.providers.google.cloud.secrets.secret_manager.CloudSecretManagerBackend"
      secrets-backend_kwargs          = "{\"connections_prefix\": \"airflow-connections\", \"variables_prefix\": \"airflow-variables\", \"config_prefix\": \"airflow-config\", \"sep\": \"-\"}"
      celery-worker_concurrency       = "16"
      celery-operation_timeout        = "240"
      scheduler-parsing_processes     = "4"
      smtp-smtp_mail_from             = null
      email-from_email                = null
    }

}

variable "env_variables" {
  type        = map(string)
  description = "Variables of the airflow environment."
  default     = {}
}

variable "image_version" {
  type        = string
  description = "The version of the airflow running in the cloud composer environment."
  default     = "composer-2.9.10-airflow-2.9.3"
  # validation {
  #   condition = contains([
  #     "composer-2.9.10-airflow-2.9.3",
  #   ], var.image_version)
  #   error_message = "Provided image version is not yet approved by Helix Platform team. Approved image versions are: composer-2.9.10-airflow-2.9.3"
  # }
}

variable "pypi_packages" {
  type        = map(string)
  description = " Custom Python Package Index (PyPI) packages to be installed in the environment. Keys refer to the lowercase package name (e.g. \"numpy\")."
  
  default = {
      apache-airflow-providers-http       = "==4.5.0"
      google-cloud-bigquery-storage       = "==2.32.0"
      tableauserverclient                 = "==0.33"
      apache-airflow-providers-pagerduty  = "==3.8.1"
    }

}

variable "use_private_environment" {
  description = "Create a private environment."
  type        = bool
  default     = true
}

variable "cloud_composer_connection_subnetwork" {
  description = "Subnetwork self-link. When specified, the environment will use Private Service Connect instead of VPC peerings to connect to CloudSQL in the Tenant Project. IP address of psc endpoint is allocated from this subnet"
  type        = string
  default     = null
}

variable "cloud_sql_ipv4_cidr" {
  description = "The CIDR block from which IP range in tenant project will be reserved for Cloud SQL private service access. Required if VPC peering is used to connect to CloudSql instead of PSC"
  type        = string
  default     = null
}

variable "master_ipv4_cidr" {
  description = "The CIDR block from which IP range in tenant project will be reserved for the GKE master. Required when `use_private_environment` and `enable_private_endpoint` is `true`"
  type        = string
  default     = null
}

variable "enable_private_endpoint" {
  description = "Configure private access to the cluster endpoint. If true, access to the public endpoint of the GKE cluster is denied"
  type        = bool
  default     = true
}

variable "enable_privately_used_public_ips" {
  description = "When enabled, IPs from public (non-RFC1918) ranges can be used for pod_ip_allocation_range_name and service_ip_allocation_range_name."
  type        = bool
  default     = false
}

variable "cloud_composer_network_ipv4_cidr_block" {
  description = "The CIDR block from which IP range in tenant project will be reserved. Required if VPC peering is used to connect to CloudSql instead of PSC"
  type        = string
  default     = null
}

variable "maintenance_start_time" {
  description = "Time window specified for daily or recurring maintenance operations in RFC3339 format"
  type        = string
  default     = null
}

variable "maintenance_end_time" {
  description = "Time window specified for recurring maintenance operations in RFC3339 format"
  type        = string
  default     = null
}

variable "maintenance_recurrence" {
  description = "Frequency of the recurring maintenance window in RFC5545 format."
  type        = string
  default     = null
}

variable "environment_size" {
  type        = string
  description = "The environment size controls the performance parameters of the managed Cloud Composer infrastructure that includes the Airflow database. Values for environment size are: `ENVIRONMENT_SIZE_SMALL`, `ENVIRONMENT_SIZE_MEDIUM`, and `ENVIRONMENT_SIZE_LARGE`."
  default     = "ENVIRONMENT_SIZE_SMALL"
}

variable "scheduler" {
  type = object({
    cpu        = string
    memory_gb  = number
    storage_gb = number
    count      = number
  })
  default = {
    cpu        = 4
    memory_gb  = 8
    storage_gb = 2
    count      = 2
  }
  description = "Configuration for resources used by Airflow schedulers."
}

variable "web_server" {
  type = object({
    cpu        = string
    memory_gb  = number
    storage_gb = number
  })
  default = {
    cpu        = 1
    memory_gb  = 4
    storage_gb = 1
  }
  description = "Configuration for resources used by Airflow web server."
}

variable "worker" {
  type = object({
    cpu        = string
    memory_gb  = number
    storage_gb = number
    min_count  = number
    max_count  = number
  })
  default = {
    cpu        = 8
    memory_gb  = 16
    storage_gb = 2
    min_count  = 2
    max_count  = 4
  }
  description = "Configuration for resources used by Airflow workers."
}

variable "triggerer" {
  type = object({
    cpu       = string
    memory_gb = number
    count     = number
  })
  default     = null
  description = " Configuration for resources used by Airflow triggerer"
}

variable "master_authorized_networks" {
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  default     = []
  description = "List of master authorized networks. If none are provided, disallow external access (except the cluster node IPs, which GKE automatically whitelists)."
}

variable "grant_sa_agent_permission" {
  type        = bool
  default     = true
  description = "Cloud Composer relies on Workload Identity as Google API authentication mechanism for Airflow. "
}

variable "scheduled_snapshots_config" {
  type = object({
    enabled                    = optional(bool, false)
    snapshot_location          = optional(string)
    snapshot_creation_schedule = optional(string)
    time_zone                  = optional(string)
  })
  default     = null
  description = "The recovery configuration settings for the Cloud Composer environment"
}

variable "storage_bucket" {
  description = "Name of an existing Cloud Storage bucket to be used by the environment"
  type        = string
  default     = null
}

variable "resilience_mode" {
  description = "Cloud Composer 2.1.15 or newer only. The resilience mode states whether high resilience is enabled for the environment or not. Values for resilience mode are `HIGH_RESILIENCE` for high resilience and `STANDARD_RESILIENCE` for standard resilience"
  type        = string
  default     = "STANDARD_RESILIENCE"
}

variable "cloud_data_lineage_integration" {
  description = "Whether or not Dataplex data lineage integration is enabled. Cloud Composer environments in versions composer-2.1.2-airflow-..* and newer)"
  type        = bool
  default     = true
}

variable "web_server_network_access_control" {
  type = list(object({
    allowed_ip_range = string
    description      = string
  }))
  default     = null
  description = "The network-level access control policy for the Airflow web server. If unspecified, no network-level access restrictions are applied"
}

variable "kms_key_name" {
  description = "Customer-managed Encryption Key fully qualified resource name, i.e. projects/project-id/locations/location/keyRings/keyring/cryptoKeys/key."
  type        = string
  default     = null
}

variable "task_logs_retention_storage_mode" {
  description = "The mode of storage for Airflow workers task logs. Values for storage mode are CLOUD_LOGGING_ONLY to only store logs in cloud logging and CLOUD_LOGGING_AND_CLOUD_STORAGE to store logs in cloud logging and cloud storage. Cloud Composer 2.0.23 or newer only"
  type        = string
  default     = "CLOUD_LOGGING_AND_CLOUD_STORAGE"
}
