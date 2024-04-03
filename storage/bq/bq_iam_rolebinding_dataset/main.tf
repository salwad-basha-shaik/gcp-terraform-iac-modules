module "helper" {
  source   = "./helper"
  bindings = var.bindings
  mode     = var.mode
  entities = var.bigquery_datasets
}

resource "google_bigquery_dataset_iam_member" "bigquery_dataset_iam_additive" {
  for_each   = module.helper.set_additive
  project    = var.project
  dataset_id = module.helper.bindings_additive[each.key].name
  role       = module.helper.bindings_additive[each.key].role
  member     = module.helper.bindings_additive[each.key].member
}