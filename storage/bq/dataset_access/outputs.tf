// modules/bq_iam_rolebinding_dataset/outputs.tf

output "dataset_id" {
  description = "List of dataset IDs for which IAM bindings have been created."
  value       = [for access in var.dataset_access : access.dataset_id]
}
