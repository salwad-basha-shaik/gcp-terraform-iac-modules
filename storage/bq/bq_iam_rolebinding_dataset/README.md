<!-- BEGIN_TF_DOCS -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | n/a |


## Usage

```hcl
locals {
  project_vars = can(file("${get_terragrunt_dir()}/project.hcl")) ? read_terragrunt_config("project.hcl") : read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//storage/bq/bq_iam_rolebinding_dataset?ref=main"
}
inputs = {
  project            = local.project
  dataset_id         = ["bqmodule_view_without_pii"]

  bindings = {
    "roles/bigquery.dataViewer" = [
      "serviceAccount:sa-sakeyrotate-test1@analytics-poc-admin.iam.gserviceaccount.com",
      "group:my-group@my-org.com",
      "user:alkumar@equinix.com",
    ]
  }
}


```


## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_helper"></a> [helper](#module\_helper) | ./helper | n/a |

## Resources

| Name | Type |
|------|------|
| [google_bigquery_dataset_iam_member.bigquery_dataset_iam_additive](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/bigquery_dataset_iam_member) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_bigquery_datasets"></a> [bigquery\_datasets](#input\_bigquery\_datasets) | BigQuery dataset IDs list to add the IAM policies/bindings | `list(string)` | n/a | yes |
| <a name="input_bindings"></a> [bindings](#input\_bindings) | Map of role (key) and list of members (value) to add the IAM policies/bindings | `map(any)` | n/a | yes |
| <a name="input_mode"></a> [mode](#input\_mode) | Mode for adding the IAM policies/bindings, additive and authoritative | `string` | `"additive"` | no |
| <a name="input_project"></a> [project](#input\_project) | Project to add the IAM policies/bindings | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_bigquery_datasets"></a> [bigquery\_datasets](#output\_bigquery\_datasets) | Bigquery dataset IDs which received for bindings. |
| <a name="output_members"></a> [members](#output\_members) | Members which were bound to the bigquery datasets. |
| <a name="output_roles"></a> [roles](#output\_roles) | Roles which were assigned to members. |
<!-- END_TF_DOCS -->
