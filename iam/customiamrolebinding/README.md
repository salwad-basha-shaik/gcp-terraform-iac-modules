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
  source = "iam/customiamrolebinding"
}
include {
  path = find_in_parent_folders()
}

inputs = {
# custom_role ="CustomRole2"
 project_id ="analytics-poc-admin"
# members=["user:pkasireddy@equinix.com"]

 custom_role = {
  "custom_role_1" = {
    role_name = "projects/analytics-poc-admin/roles/CustomRole2"
    members   = ["user:username","user:username","user:username"]
  }
  "custom_role_2" = {
    #role_name = "roles/viewer"
    role_name ="projects/analytics-poc-admin/roles/CustomRole1"
    members   = ["group:group-email-address","user:username","user:username"]
  }
  "custom_role_3" = {
    role_name = "roles/viewer"
    members   = ["user:username","group:group-email-address","group:group-email-address"]
  }
}
}
```

## Resources

| Name | Type |
|------|------|
| [google_project_iam_binding.custom_role_binding](https://registry.terraform.io/providers/hashicorp/google/4.7.0/docs/resources/project_iam_binding) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_custom_role"></a> [custom\_role](#input\_custom\_role) | List of role bindings | <pre>map(object({<br>    role_name = string<br>    members   = list(string)<br>  }))</pre> | n/a | yes |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | Google Cloud project ID | `any` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_custom_role_bindings"></a> [custom\_role\_bindings](#output\_custom\_role\_bindings) | Bindings of custom roles to members |
<!-- END_TF_DOCS -->
