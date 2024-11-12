<!-- BEGIN_TF_DOCS -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | n/a |

## Examples
```hcl
locals {
  project_vars = can(file("${get_terragrunt_dir()}/project.hcl")) ? read_terragrunt_config("project.hcl") : read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//storage/bq/bq_dataset_access?ref=main"
}

include {
  path = find_in_parent_folders()
}

inputs = {
  project            = local.project
  dataset_id         = "BQ_DM"  
  access = {
  "access1" = {
    role           = "organizations/177206826703/roles/CustomRole580"
    group_by_email = "gcp-ccoe-cloudops-engineers@equinix.com"
  },
  "access2" = {
    role           = "organizations/177206826703/roles/CustomRole580"
    user_by_email  = "guthamaraj@equinix.com"
  }
  }
  
  }



locals {
  project_vars = can(file("${get_terragrunt_dir()}/project.hcl")) ? read_terragrunt_config("project.hcl") : read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//storage/bq/bq_dataset_access?ref=main"
}

include {
  path = find_in_parent_folders()
}

inputs = {
  project            = local.project
  dataset_id         = "BQ_DM"  
  access = {
  "access_xyz" = {
    role           = "organizations/177206826703/roles/CustomRole580"
    user_by_email  = "pkasireddy@equinix.com"
  }
  }
  }

```
## Resources

| Name | Type |
|------|------|
| [google_bigquery_dataset_iam_member.bigquery_dataset_iam_additive](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/bigquery_dataset_iam_member) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_dataset_id"></a> [dataset\_id](#input\_dataset\_id) | Unique ID for the dataset being provisioned. | `string` | n/a | yes |
| <a name="input_iam_members"></a> [iam\_members](#input\_iam\_members) | The list of IAM members to grant permissions on the BQ Datasets. | <pre>list(object({<br>    role   = string<br>    member = string<br>  }))</pre> | `[]` | no |
| <a name="input_mode"></a> [mode](#input\_mode) | Mode for adding the IAM policies/bindings, additive and authoritative | `string` | `"additive"` | no |
| <a name="input_project"></a> [project](#input\_project) | Project to add the IAM policies/bindings | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_dataset_id"></a> [dataset\_id](#output\_dataset\_id) | The Bigquery Dataset which need access |
<!-- END_TF_DOCS -->
