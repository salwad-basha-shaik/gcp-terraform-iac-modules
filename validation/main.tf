terraform {
  required_version = ">= 1.9.8"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 4.42, < 5.0"
    }
  }
}

locals {
  all_labels_from_yaml  = yamldecode(file(var.labels_yaml_path))
  mandatory_labels_keys = local.all_labels_from_yaml.mandatory_labels_keys
  required_project_prefix  = local.all_labels_from_yaml.required_project_prefix
  required_bucket_prefix  = local.all_labels_from_yaml.required_bucket_prefix

  missing_labels = [ for k in local.mandatory_labels_keys : k if !contains(keys(var.labels), k) ]
  project_name_valid = var.project_name == "" || startswith(var.project_name, local.required_project_prefix)
  bucket_name_valid = var.bucket_name == "" || startswith(var.bucket_name, local.required_bucket_prefix)
  project_id_valid = (
  var.project_id == "" ||
  (
    can(regex("^${var.platform}-[a-z0-9-]+-${var.environment}$", var.project_id))
    && length(var.project_id) >= 6
    && length(var.project_id) <= 30
  )
)
}

resource "null_resource" "labels_validation" {
  triggers = {
    always_run = timestamp()
  }

  lifecycle {

    precondition {
      condition     = length(local.missing_labels) == 0
      error_message = "ERROR: Missing mandatory labels: ${join(", ", local.missing_labels)}"
    }
    precondition {
      condition     = local.project_name_valid
      error_message = "ERROR: Project name must start with '${local.required_project_prefix}'. Provided: '${var.project_name}'"
    }
    precondition {
      condition     = local.bucket_name_valid
      error_message = "ERROR: GCS Bucket name must start with '${local.required_bucket_prefix}'. Provided: '${var.bucket_name}'"
    }
    precondition {
      condition     = local.project_id_valid
      error_message = "Project ID must start with 'platform and ends with environment name', contain only lowercase letters, numbers, and hyphens, and be 6-30 characters. Provided: '${var.project_id}'"
    }

  }
}