locals {
  mandatory_labels = {
    created_by = "ccoe"
  }
  final_labels = merge(var.labels, local.mandatory_labels)
}
