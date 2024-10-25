locals {
  # Flatten IAM bindings with a unique index for uniqueness
  dataset_iam_bindings = flatten([
    for dataset_id in var.dataset_ids : [
      for iam_member in var.iam_members : {
        project     = var.project  # Include the project for each binding
        dataset_id  = dataset_id
        role        = iam_member.role
        member      = iam_member.member
        unique_key  = "${dataset_id}-${iam_member.role}-${iam_member.member}-${count.index}" # Unique key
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
