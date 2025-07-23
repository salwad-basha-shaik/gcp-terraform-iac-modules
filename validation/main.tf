locals {
  all_labels_from_yaml  = yamldecode(file(var.labels_yaml_path))
  mandatory_labels_keys = local.all_labels_from_yaml.mandatory_labels_keys

  missing_labels = [
    for k in local.mandatory_labels_keys : k
    if !contains(keys(var.labels), k)
  ]
}

resource "null_resource" "labels_validation" {
  count = length(local.missing_labels) > 0 ? 1 : 0

  provisioner "local-exec" {
    command = "echo ERROR: Missing mandatory labels: ${join(", ", local.missing_labels)}"
  }
}