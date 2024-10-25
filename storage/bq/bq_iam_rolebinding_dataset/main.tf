locals {
  dataset_iam_bindings = flatten([
    for dataset in local.dataset_roles : [
      for idx, role in dataset.roles : {
        dataset_id = dataset.dataset_id
        role       = role
        member     = dataset.service_account
        unique_key = "${dataset.dataset_id}-${role}-${dataset.service_account}-${idx}" // Adding index for uniqueness
      }
    ]
  ])

  unique_dataset_iam_bindings = {
    for binding in local.dataset_iam_bindings :
    binding.unique_key => binding
  }
}

resource "google_bigquery_dataset_iam_member" "bigquery_dataset_iam_additive" {
  for_each = local.unique_dataset_iam_bindings

  project    = var.project
  dataset_id = each.value.dataset_id
  role       = each.value.role
  member     = each.value.member
}
