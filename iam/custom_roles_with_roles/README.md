<!-- BEGIN_TF_DOCS -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | n/a |

## Example

```hcl
for project level custom role creation:
locals {
  project_vars = can(file("${get_terragrunt_dir()}/project.hcl")) ? read_terragrunt_config("project.hcl") : read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project      = local.project_vars.locals.project_id
}


terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//iam/custom_roles_with_roles?ref=customrole_withroles"
}
include {
  path = find_in_parent_folders()
}
inputs = {
  target_level         = "project"
  target_id            = local.project
  role_id              = "custom_role_id_testing"
  title                = "Custom Role testing Title"
  description          = "Custom Role testing Description"
  base_roles           = ["roles/iam.serviceAccountAdmin"]
  permissions          = ["iam.roles.list", "iam.roles.create", "iam.roles.delete"]
  excluded_permissions = ["iam.serviceAccounts.setIamPolicy","iam.serviceAccounts.delete"]
}

```
```hcl
for org level custom role creation:

locals {
  project_vars = can(file("${get_terragrunt_dir()}/project.hcl")) ? read_terragrunt_config("project.hcl") : read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project      = local.project_vars.locals.project_id
}


terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//iam/custom_roles_with_roles?ref=main"
}
include {
  path = find_in_parent_folders()
}
inputs = {
  target_level         = "org"
  target_id            = local.project
  role_id              = "custom_role_id_testing_org"
  title                = "Custom Role testing org"
  description          = "Custom Role testing Description"
  base_roles           = ["roles/bigquery.jobUser","roles/bigquery.dataOwner"]
  permissions          = ["iam.roles.list", "iam.roles.create"]
  excluded_permissions = ["bigquery.jobs.create","bigquery.datasets.delete"]
}


```

## Resources

| Name | Type |
|------|------|
| [google_organization_iam_custom_role.org-custom-role](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/organization_iam_custom_role) | resource |
| [google_project_iam_custom_role.project-custom-role](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_iam_custom_role) | resource |
| [google_iam_role.role_permissions](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/iam_role) | data source |
| [google_iam_testable_permissions.unsupported_permissions](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/iam_testable_permissions) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_base_roles"></a> [base\_roles](#input\_base\_roles) | List of base predefined roles to use to compose custom role. | `list(string)` | `[]` | no |
| <a name="input_description"></a> [description](#input\_description) | Description of Custom role. | `string` | `""` | no |
| <a name="input_excluded_permissions"></a> [excluded\_permissions](#input\_excluded\_permissions) | List of permissions to exclude from custom role. | `list(string)` | `[]` | no |
| <a name="input_permissions"></a> [permissions](#input\_permissions) | IAM permissions assigned to Custom Role. | `list(string)` | n/a | yes |
| <a name="input_role_id"></a> [role\_id](#input\_role\_id) | ID of the Custom Role. | `string` | n/a | yes |
| <a name="input_stage"></a> [stage](#input\_stage) | The current launch stage of the role. Defaults to GA. | `string` | `"GA"` | no |
| <a name="input_target_id"></a> [target\_id](#input\_target\_id) | Variable for project or organization ID. | `string` | n/a | yes |
| <a name="input_target_level"></a> [target\_level](#input\_target\_level) | String variable to denote if custom role being created is at project or organization level. | `string` | `"project"` | no |
| <a name="input_title"></a> [title](#input\_title) | Human-readable title of the Custom Role, defaults to role\_id. | `string` | `""` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_custom_role_id"></a> [custom\_role\_id](#output\_custom\_role\_id) | ID of the custom role created. |
<!-- END_TF_DOCS -->