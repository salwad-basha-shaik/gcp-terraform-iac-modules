<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 0.13 |
| <a name="requirement_google"></a> [google](#requirement\_google) | >= 3.53, < 5.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | >= 3.53, < 5.0 |

## Example
```hcl
terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//security/project?ref=main"
}


include {
  path = find_in_parent_folders()
}

inputs = {
project_id ="ccoe-test-project-ccoe28"
project_name ="ccoe-test-project-ccoe28"
parent_folder_id = "837494936418"
environment = "dev"
purpose = "test_count"
labels = {
    costcenter   = "607"
    department   = "ccoe"
    projectname  = "analytic-poc-admin"
    projectcode  = "analytic-poc-admin"
    environment  = "dev"
    application  = "helix"
    application-role = "app"
    cloud-service-name = "gcp"
    data-classification = "internal"
    data-owner  = "pkasireddy"
    deployment-date ="20-7-23"
    software-version ="3-1"
  }
parent_type="folders"
role_bindings = {
  "role_binding_1" = {
    role_name = "roles/viewer"
    members   = ["user:username"]
  }
  "role_binding_2" = {
    role_name = "roles/editor"
    members   = ["user:username"]
  }
}
}
```

## Resources

| Name | Type |
|------|------|
| [google_project.new_project](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project) | resource |
| [google_project_iam_binding.my_binding](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_iam_binding) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_labels"></a> [labels](#input\_labels) | A set of key/value label pairs to assign to the project. | `map(string)` | `null` | no |
| <a name="input_parent_folder_id"></a> [parent\_folder\_id](#input\_parent\_folder\_id) | ID of the parent folder | `string` | n/a | yes |
| <a name="input_parent_type"></a> [parent\_type](#input\_parent\_type) | Type of the parent resource. One of `organizations` or `folders`. | `string` | `"folders"` | no |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | ID of the project | `string` | n/a | yes |
| <a name="input_project_name"></a> [project\_name](#input\_project\_name) | Name of the project | `string` | n/a | yes |
| <a name="input_role_bindings"></a> [role\_bindings](#input\_role\_bindings) | List of role bindings | <pre>map(object({<br>    role_name = string<br>    members   = list(string)<br>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_project_id"></a> [project\_id](#output\_project\_id) | ID of the created GCP project. |
<!-- END_TF_DOCS -->
