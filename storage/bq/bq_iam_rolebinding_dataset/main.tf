locals {
  # Group IAM bindings by dataset and member to avoid duplicate keys
  dataset_iam_bindings = flatten([
    for dataset in var.dataset_ids : [
      for iam_member in var.iam_members : [
        for role in iam_member.role : {
          dataset_id = dataset
          role       = role
          member     = iam_member.member
        }
      ]
    ]
  ])
}

resource "google_bigquery_dataset_iam_member" "bigquery_dataset_iam_additive" {
  # Ensure unique keys by combining dataset_id, role, and member
  for_each = {
    for binding in local.dataset_iam_bindings : "${binding.dataset_id}-${binding.role}-${binding.member}" => binding
  }

  project    = var.project
  dataset_id = each.value.dataset_id
  role       = each.value.role
  member     = each.value.member
}
