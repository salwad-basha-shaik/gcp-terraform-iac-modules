locals {
  # Create dataset IAM bindings without duplicates
  dataset_iam_bindings = flatten([
    for dataset in local.dataset_roles : [
      for role in dataset.roles : {
        dataset_id = dataset.dataset_id
        role       = role
        member     = dataset.service_account
      }
    ]
  ])
  
  # Create a unique key for each IAM binding
  unique_dataset_iam_bindings = [
    for binding in local.dataset_iam_bindings :
    {
      key   = "${binding.dataset_id}-${binding.role}-${binding.member}"
      value = binding
    }
  ]

  # Remove duplicates by grouping by the unique key
  deduped_dataset_iam_bindings = {
    for binding in local.unique_dataset_iam_bindings :
    binding.key => binding.value
  }
}

resource "google_bigquery_dataset_iam_member" "bigquery_dataset_iam_additive" {
  for_each = local.deduped_dataset_iam_bindings

  project    = var.project
  dataset_id = each.value.dataset_id
  role       = each.value.role
  member     = each.value.member
}
