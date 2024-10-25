
locals {
  # Flatten the dataset access for IAM bindings
  dataset_iam_bindings = flatten([
    for access in var.dataset_access : [
      for role in access.roles : {
        project         = access.project
        dataset_id     = access.dataset_id
        role           = role
        member         = access.service_account
        unique_key     = "${access.dataset_id}-${role}-${access.service_account}" # Unique key for each binding
      }
    ]
  ])
}

# Resource to create IAM bindings
resource "google_bigquery_dataset_iam_member" "bigquery_dataset_iam_additive" {
  for_each = {
    for binding in local.dataset_iam_bindings : binding.unique_key => binding
  }

  project    = each.value.project
  dataset_id = each.value.dataset_id
  role       = each.value.role
  member     = each.value.member
}
