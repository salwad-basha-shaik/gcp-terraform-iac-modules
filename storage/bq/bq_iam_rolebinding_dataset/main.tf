locals {
  dataset_iam_bindings = flatten([
    for dataset in local.dataset_roles : [
      for role in dataset.roles : {
        dataset_id = dataset.dataset_id
        role       = role
        member     = dataset.service_account
      }
    ]
  ])

  # Creating a map for unique IAM bindings to filter out duplicates
  unique_dataset_iam_bindings = {
    for binding in local.dataset_iam_bindings :
    "${binding.dataset_id}-${binding.role}-${binding.member}" => binding
  }
}

resource "google_bigquery_dataset_iam_member" "bigquery_dataset_iam_additive" {
  for_each = local.unique_dataset_iam_bindings

  project    = var.project
  dataset_id = each.value.dataset_id
  role       = each.value.role
  member     = each.value.member
}
