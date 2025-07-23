locals {
  all_labels_from_yaml  = yamldecode(file(var.labels_yaml_path))
  mandatory_labels_keys = local.all_labels_from_yaml.mandatory_labels_keys

  missing_labels = [
    for k in local.mandatory_labels_keys : k
    if !contains(keys(var.labels), k)
  ]
  project_name_valid = var.project_name == "" || startswith(var.project_name, var.required_project_prefix)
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
      error_message = "ERROR: Project name must start with '${var.required_project_prefix}'. Provided: '${var.project_name}'"
    }

  }
}