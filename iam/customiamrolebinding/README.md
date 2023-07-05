<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.0.0 |
| <a name="requirement_google"></a> [google](#requirement\_google) | 4.7.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | 4.7.0 |

## Example

```hcl
terraform {
  source = "/iamrolebinding"
}
include {
  path = find_in_parent_folders()
}

inputs = {
custom_role ="CustomRole2"
project_id ="analytics-poc-admin"
members=["user:username"]
}

```

## Resources

| Name | Type |
|------|------|
| [google_project_iam_binding.custom_role_binding](https://registry.terraform.io/providers/hashicorp/google/4.7.0/docs/resources/project_iam_binding) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_custom_role"></a> [custom\_role](#input\_custom\_role) | Name of the custom IAM role | `any` | n/a | yes |
| <a name="input_members"></a> [members](#input\_members) | List of IAM members to bind to the custom role | `list(string)` | n/a | yes |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | Google Cloud project ID | `any` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_binding_members"></a> [binding\_members](#output\_binding\_members) | n/a |
<!-- END_TF_DOCS -->