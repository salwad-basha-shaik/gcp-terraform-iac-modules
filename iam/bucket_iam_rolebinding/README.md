<!-- BEGIN_TF_DOCS -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | n/a |

## Modules
```hcl
terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//iam/bucket_iam_rolebinding?ref=bucket_iam_binding"
}

include {
  path = find_in_parent_folders()
}

inputs = {
   bucket_name = "gcp-team-terraform-data"
   iam_members = [
    {
    role   = "roles/storage.objectCreator"
    member = "user:ymanickam@equinix.com"
    },
    {
    role   = "roles/storage.objectUser"
    member = "group:gcp-hlx-itds-contract-ai-datascientists@equinix.com"
    },
    {
    role   = "roles/storage.folderAdmin"
    member = "serviceAccount:sa-hlx-contract-ai-vai-dev@eqx-helix-svc-act-dev.iam.gserviceaccount.com"
    } ]
}
```

## Resources

| Name | Type |
|------|------|
| [google_storage_bucket_iam_member.members](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_bucket_iam_member) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_bucket_name"></a> [bucket\_name](#input\_bucket\_name) | The name of the bucket. | `string` | n/a | yes |
| <a name="input_iam_members"></a> [iam\_members](#input\_iam\_members) | The list of IAM members to grant permissions on the bucket. | <pre>list(object({<br>    role   = string<br>    member = string<br>  }))</pre> | `[]` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_bucket"></a> [bucket](#output\_bucket) | The storage bucket which need access |
<!-- END_TF_DOCS -->
