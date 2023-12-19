output "iam_binding_ids" {
  value = google_service_account_iam_binding.iam_binding[*].id
}

output "iam_binding_names" {
  value = google_service_account_iam_binding.iam_binding[*].name
}
