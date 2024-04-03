<!-- BEGIN_TF_DOCS -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | n/a |

## Example
```hcl
terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//iam/org_iam_member_binding?ref=main"
}

include {
  path = find_in_parent_folders()
}

inputs = {
  org_id  = local.project
  iam_members = [
    {
      role   = "roles/storage.admin"
      member = "user:ymanickam@equinix.com"
    },
    {
      role   = "roles/storage.folderAdmin"
      member = "serviceAccount:sa-hlx-contract-ai-vai-dev@eqx-helix-svc-act-dev.iam.gserviceaccount.com"
  }]
}
```
## Resources

| Name | Type |
|------|------|
| [google_organization_iam_member.org_iam_member](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/organization_iam_member) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_iam_members"></a> [iam\_members](#input\_iam\_members) | The list of IAM members to grant permissions on the bucket. | <pre>list(object({<br>    role   = string<br>    member = string<br>  }))</pre> | n/a | yes |
| <a name="input_org_id"></a> [org\_id](#input\_org\_id) | Org id | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_org_id"></a> [org\_id](#output\_org\_id) | Org id. |
| <a name="output_roles"></a> [roles](#output\_roles) | Project roles. |
<!-- END_TF_DOCS -->