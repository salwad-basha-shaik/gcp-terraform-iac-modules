<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_google"></a> [google](#requirement\_google) | 3.81.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | 3.81.0 |

## Example
```hcl
for project level custom role creation:

locals {
  project_vars     = read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//iam/custom_role?ref=main"
}
include {
  path = find_in_parent_folders()
}
inputs = {
  project_id                  = local.project
  custom_role_id              = "CustomRole1new"
  custom_role_title           = "test-custom-role1new"
  custom_role_description     = "test-custom-role1new"
  custom_role_permissions     = ["iam.serviceAccounts.create", "aiplatform.pipelineJobs.get"]
}
```
```hcl
for org level custom role creation:

locals {
  project_vars     = read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//iam/custom_role?ref=main"
}
include {
  path = find_in_parent_folders()
}
inputs = {
  org_id            = local.project
  custom_role_id              = "CustomRole1new"
  custom_role_title           = "test-custom-role1new"
  custom_role_description     = "test-custom-role1new"
  custom_role_permissions     = ["iam.serviceAccounts.create", "aiplatform.pipelineJobs.get"]
}
```
## Resources

| Name | Type |
|------|------|
| [google_project_iam_custom_role.custom_role1](https://registry.terraform.io/providers/hashicorp/google/3.81.0/docs/resources/project_iam_custom_role) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_custom_role_description"></a> [custom\_role\_description](#input\_custom\_role\_description) | The description of the custom IAM role. | `string` | n/a | yes |
| <a name="input_custom_role_id"></a> [custom\_role\_id](#input\_custom\_role\_id) | The ID of the custom IAM role. | `string` | n/a | yes |
| <a name="input_custom_role_permissions"></a> [custom\_role\_permissions](#input\_custom\_role\_permissions) | The list of permissions to be associated with the custom IAM role. | `list(string)` | n/a | yes |
| <a name="input_custom_role_title"></a> [custom\_role\_title](#input\_custom\_role\_title) | The title of the custom IAM role. | `string` | n/a | yes |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | The ID of the project where the custom IAM role will be created. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_custom_role_id"></a> [custom\_role\_id](#output\_custom\_role\_id) | The ID of the created custom IAM role. |
| <a name="output_custom_role_name"></a> [custom\_role\_name](#output\_custom\_role\_name) | The name of the created custom IAM role. |
<!-- END_TF_DOCS -->
