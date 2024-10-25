# In your module (e.g., bq_iam_rolebinding_dataset/main.tf)

locals {
  # Flatten IAM bindings and add unique index
  dataset_iam_bindings = flatten([
    for dataset_id in var.dataset_ids : [
      for idx, iam_member in var.iam_members : {
        dataset_id = dataset_id
        role       = iam_member.role
        member     = iam_member.member
        unique_key = "${dataset_id}-${iam_member.role}-${iam_member.member}-${idx}" # Adding index for uniqueness
      }
    ]
  ])
}

# Resource to create IAM bindings
# Resource to create IAM bindings
resource "google_bigquery_dataset_iam_member" "bigquery_dataset_iam_additive" {
  for_each = {
    for binding in local.dataset_iam_bindings : binding.unique_key => binding
  }

  # Directly using the project variable. Assuming var.project is a single value or correctly indexed if it's a list.
  project    = var.project
  dataset_id = each.value.dataset_id
  role       = each.value.role
  member     = each.value.member
}
