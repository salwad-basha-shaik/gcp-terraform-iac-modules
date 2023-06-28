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

## Modules Example

terraform {
  source = "../../../../../project_module"
}


include {
  path = find_in_parent_folders()
}

inputs = {
project_id ="ccoe-test-project-ccoe28"
project_name ="ccoe-test-project-ccoe28"
# parent_folder_id = "folders/837494936418"
parent_folder_id = "837494936418"
environment = "dev"
purpose = "test_count"
parent_type="folders"
role_bindings = {
  "role_binding_1" = {
    role_name = "roles/viewer"
    members   = ["user:pkasireddy@equinix.com"]
  }
  "role_binding_2" = {
    role_name = "roles/editor"
    members   = ["user:alkumar@equinix.com"]
  }
}
}

pkasireddy@cloudshell:~/priyanka/folderproject/terragrunt_nonprod/eqx-gcp-iac-controlplane-nonprod/helix_platform/dev/folder_project_creation (analytics-poc-admin)$ ^C
pkasireddy@cloudshell:~/priyanka/folderproject/terragrunt_nonprod/eqx-gcp-iac-controlplane-nonprod/helix_platform/dev/folder_project_creation (analytics-poc-admin)$ cat terragrunt.hclfolder 
terraform {
  source = "security/folder"
}


include {
  path = find_in_parent_folders()
}

inputs = {

folder_name="testfolderccoe28"
parent_folder_id = "837494936418"
parent_type="folders"
role_bindings = {
  "role_binding_1" = {
    role_name = "roles/resourcemanager.folderViewer"
    members   = ["user:username"]
  }
  "role_binding_2" = {
    role_name = "roles/resourcemanager.projectCreator"
    members   = ["user:username"]
  }
}
}

## Resources

| Name | Type |
|------|------|
| [google_folder.new_folder](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/folder) | resource |
| [google_folder_iam_binding.folder_binding](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/folder_iam_binding) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_folder_name"></a> [folder\_name](#input\_folder\_name) | Name of the folder | `string` | n/a | yes |
| <a name="input_parent_folder_id"></a> [parent\_folder\_id](#input\_parent\_folder\_id) | ID of the parent folder | `string` | n/a | yes |
| <a name="input_parent_type"></a> [parent\_type](#input\_parent\_type) | Type of the parent resource. One of `organizations` or `folders`. | `string` | `"folders"` | no |
| <a name="input_role_bindings"></a> [role\_bindings](#input\_role\_bindings) | List of role bindings | <pre>map(object({<br>    role_name = string<br>    members   = list(string)<br>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_folder_id"></a> [folder\_id](#output\_folder\_id) | ID of the created GCP folder. |
<!-- END_TF_DOCS -->
