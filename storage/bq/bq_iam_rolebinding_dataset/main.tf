locals {
  # Flatten dataset IAM bindings
  dataset_iam_bindings = flatten([
    for dataset_id in var.dataset_ids : [
      for member in var.iam_members : {
        dataset_id = dataset_id
        role       = member.role
        member     = member.member
      }
    ]
  ])
}

resource "google_bigquery_dataset_iam_member" "bigquery_dataset_iam_additive" {
  for_each = {
    for binding in local.dataset_iam_bindings : "${binding.dataset_id}-${binding.role}-${binding.member}" => binding
  }

  project    = var.project
  dataset_id = each.value.dataset_id
  role       = each.value.role
  member     = each.value.member
}
