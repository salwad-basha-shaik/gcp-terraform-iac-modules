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

## Example -to create project under folder
```hcl
terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//security/project?ref=main"
}

include {
  path = find_in_parent_folders()
}
inputs = {
project_id ="test-test-np"
project_name ="test-test-np"
parent_folder_id = "744431212832"
billing_account = "010X29-31CBCF-6BU3EF"
labels = {
    costcenter   = "614"
    department   = "test-test-np"
    projectname  = "test-test-np"
    projectcode  = "test-test-np"
    environment  = "dev"
    application  = "dcs-reporting"
    application-role = ""
    cloud-service-name = "gcp"
    data-classification = "internal"
    data-owner  = "test"
    deployment-date ="19-1-23"
    software-version =""
  }
parent_type="folders"
role_bindings = {
  "role_binding_1" = {
    role_name = "roles/viewer"
    members   = ["user:test@equinix.com"]
  }
}
}
```
## Example -to create project under Organization level

```hcl
terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//security/project?ref=main"
}

include {
  path = find_in_parent_folders()
}
inputs = {
project_id ="ccoe-feb1-project-test123"
project_name ="ccoe-feb1-project-test123"
use_organization = true
org_id = "177206826703"
billing_account = "016570-A32BBB-5D009A"
labels = {
    costcenter   = "607"
    department   = "ccoe"
    projectname  = "ccoe-feb1-project-test123"
    projectcode  = "ccoe-feb1-project-test123"
    environment  = "dev"
    application  = "helix"
    application-role = "app"
    cloud-service-name = "gcp"
    data-classification = "internal"
    data-owner  = "test"
    deployment-date ="1-17-23"
    software-version =""
  }
role_bindings = {
  "role_binding_1" = {
    role_name = "roles/viewer"
    members   = ["user:test@equinix.com"]
  }
  "role_binding_2" = {
    role_name = "roles/editor"
    members   = ["user:test123@equinix.com"]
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
| <a name="input_billing_account"></a> [billing\_account](#input\_billing\_account) | The ID of the billing account to associate this project with | `string` | n/a | yes |
| <a name="input_labels"></a> [labels](#input\_labels) | A set of key/value label pairs to assign to the project. | `map(string)` | `null` | no |
| <a name="input_org_id"></a> [org\_id](#input\_org\_id) | ID of the Organization | `string` | `null` | no |
| <a name="input_parent_folder_id"></a> [parent\_folder\_id](#input\_parent\_folder\_id) | ID of the parent folder | `string` | `null` | no |
| <a name="input_parent_type"></a> [parent\_type](#input\_parent\_type) | Type of the parent resource. One of `organizations` or `folders`. | `string` | `null` | no |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | ID of the project | `string` | n/a | yes |
| <a name="input_project_name"></a> [project\_name](#input\_project\_name) | Name of the project | `string` | n/a | yes |
| <a name="input_role_bindings"></a> [role\_bindings](#input\_role\_bindings) | List of role bindings | <pre>map(object({<br>    role_name = string<br>    members   = list(string)<br>  }))</pre> | `{}` | no |
| <a name="input_use_organization"></a> [use\_organization](#input\_use\_organization) | Set to true if the project is organized at the organization level, false if in a folder. | `bool` | `false` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_project_id"></a> [project\_id](#output\_project\_id) | ID of the created GCP project. |
<!-- END_TF_DOCS -->