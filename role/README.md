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
parent_type: project  # Where the role is created — 'org' means organization-level, 'project' means project-level.
parent_id: "protostar-uat" # The organization ID or project ID where the role is created.
role_id: "Customreadwritenodelete" # The unique ID used to identify the role in GCP.
role_name: "role_gtc_no_delete" # A readable name for the role. Often the same as role_id.
description: "Created on: 2021-05-04 Based on: read/write/nodelete" # A short description of what the role is for.
permissions: # The list of permissions this role gives access to.
  - storage.buckets.get
  - storage.objects.create
  - storage.objects.list
labels: # Tags to help organize and identify the role.
    application: "ccoe"
    data-classification: "internal"
    department: "cloud"
    owner: "vnarayanan-equinix-com"
    team-email: "global-it-cloudops-equinix-com"
excluded_permissions: [] # Permissions you want to exclude from the role.
roles: [] # Existing roles you want to use as a base to build this custom role.

```
```hcl
for org level custom role creation:

parent_type: org  # Where the role is created — 'org' means organization-level, 'project' means project-level.
parent_id: "177206826703" # The organization ID or project ID where the role is created.
role_id: "Eqx_Bq_Read_Write" # The unique ID used to identify the role in GCP.
role_name: "Custom Eqx_Bq_Read_Write" # A readable name for the role. Often the same as role_id.
description: "Created on: 2025-01-07 Based on: Eqx_Bq_Read_Write" # A short description of what the role is for.
permissions: # The list of permissions this role gives access to.
  - bigquery.bireservations.get
  - bigquery.bireservations.update
  - bigquery.capacityCommitments.create
  - dataform.releaseConfigs.get
  - dataform.releaseConfigs.list

labels: # Tags to help organize and identify the role.
    application: "ccoe"
    data-classification: "internal"
    department: "cloud"
    owner: "vnarayanan-equinix-com"
    team-email: "global-it-cloudops-equinix-com"
excluded_permissions: [] # Permissions you want to exclude from the role.
roles: [] # Existing roles you want to use as a base to build this custom role.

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
| <a name="input_description"></a> [description](#input\_description) | Description of Custom role. | `string` | `""` | no |
| <a name="input_excluded_permissions"></a> [excluded\_permissions](#input\_excluded\_permissions) | List of permissions to exclude from custom role. | `list(string)` | `[]` | no |
| <a name="input_parent_id"></a> [parent\_id](#input\_parent\_id) | Variable for project or organization ID. | `string` | n/a | yes |
| <a name="input_parent_type"></a> [parent\_type](#input\_parent\_type) | String variable to denote if custom role is at project or organization level. | `string` | `"project"` | no |
| <a name="input_permissions"></a> [permissions](#input\_permissions) | IAM permissions assigned to Custom Role. | `list(string)` | `[]` | no |
| <a name="input_role_id"></a> [role\_id](#input\_role\_id) | ID of the Custom Role. | `string` | n/a | yes |
| <a name="input_role_name"></a> [role\_name](#input\_role\_name) | Human-readable name of the Custom Role, defaults to role\_id. | `string` | `""` | no |
| <a name="input_roles"></a> [roles](#input\_roles) | List of base predefined roles to use to compose custom role. | `list(string)` | `[]` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_custom_role_id"></a> [custom\_role\_id](#output\_custom\_role\_id) | ID of the custom role created. |
<!-- END_TF_DOCS -->