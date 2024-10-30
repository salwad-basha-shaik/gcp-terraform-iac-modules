locals {
  dataset_iam_bindings = flatten([
    for project in var.project_list : [
      for dataset_id in project.dataset_ids : [
        for member in project.iam_members : {
          project    = project.project_id
          dataset_id = dataset_id
          role       = project.role
          member     = member
        }
      ]
    ]
  ])
}

resource "google_bigquery_dataset_iam_member" "bigquery_dataset_iam_additive" {
  for_each = {
    for binding in local.dataset_iam_bindings : "${binding.dataset_id}-${binding.role}-${binding.member}" => binding
  }

  project    = each.value.project
  dataset_id = each.value.dataset_id
  role       = each.value.role
  member     = each.value.member
}