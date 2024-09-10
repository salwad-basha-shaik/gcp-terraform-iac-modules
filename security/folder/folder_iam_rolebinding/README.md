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
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//security/folder/folder_iam_rolebinding?ref=main"
}

include {
  path = find_in_parent_folders()
}

inputs = {
   folders = "folders/folder-id"
   iam_members = [
    {
    role   = "roles/storage.objectCreator"
    member = "user:username"
    },
    {
    role   = "roles/storage.objectUser"
    member = "group:groupname"
    },
    {
    role   = "roles/storage.folderAdmin"
    member = "serviceAccount:serviceAccountname"
    } ]
}
```

## Resources

| Name | Type |
|------|------|
| [google_folder_iam_member.folder_iam_additive](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/folder_iam_member) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_folders"></a> [folders](#input\_folders) | Folders to add the IAM policies/bindings | `string` | n/a | yes |
| <a name="input_iam_members"></a> [iam\_members](#input\_iam\_members) | The list of IAM members to grant permissions on the folder. | <pre>list(object({<br>    role   = string<br>    member = string<br>  }))</pre> | `[]` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_folders"></a> [folders](#output\_folders) | Folders which received bindings. |
<!-- END_TF_DOCS -->