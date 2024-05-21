<!-- BEGIN_TF_DOCS -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | n/a |

## Example -to create a secret manager without pass secret value
```hcl
locals {
  project_vars     = read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//security/secret_manager?ref=main"
}

include {
  path = find_in_parent_folders()
}

inputs = {
  project_id         = local.project
  region             = "us-central1"
  secret_id          = "test"
  labels = {
    costcenter   = ""
    department   = "ccoe"
    projectname  = local.project
    projectcode  = local.project
    environment  = "dev"
    application  = "helix"
    application-role = "app"
    cloud-service-name = "gcp"
    data-classification = "internal"
    data-owner  = "test"
    deployment-date ="2-16-24"
    software-version =""
  }
  secret_manager_iam = {
    "secretmanager.admin" = ["user:user1@equinix.com", "user:usr2@equinix.com"]
    "secretmanager.secretAccessor" = ["user:user3@equinix.com"]
   }
  
}
```
## Example -to create a secret manager with pass secret value
```hcl
locals {
  project_vars = can(file("${get_terragrunt_dir()}/project.hcl")) ? read_terragrunt_config("project.hcl") : read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//security/secret_manager?ref=secret-update"
}

include {
  path = "${find_in_parent_folders()}"
}

inputs = {
  project_id         = local.project
  region             = "us-central1"
  secret_id          = "test1"
  create_secret_data = true
  secret_data = "123"
    labels = {
        environment           = "test"
        owner                 = "helixplatformengineering"
        application           = "helix-qa"
        costcenter            = "607"
        department            = "it-analytics"
        projectname           = local.project
        projectcode           = local.project
        application-role      = "helix-qa"
        cloud-service-name    = "project"
        data-classification   = "internal"
        data-owner            = "helixplatformengineering"
        deployment-date       = "04-23-24"
        software-version      = ""
    }
    secret_manager_iam = {
    "secretmanager.admin" = ["user:ymanickam@equinix.com"]
   }
}
```

## Resources

| Name | Type |
|------|------|
| [google_secret_manager_secret.secret_manager](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/secret_manager_secret) | resource |
| [google_secret_manager_secret_iam_member.secret_manager_secret_iam_members](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/secret_manager_secret_iam_member) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_description"></a> [description](#input\_description) | (Optional) Description of the secret store. | `string` | `null` | no |
| <a name="input_labels"></a> [labels](#input\_labels) | A set of key/value label pairs to assign to the project. | `map(string)` | `null` | no |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | (Required) The ID of the project where the secret store will be created. | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | (Required) Region of secret manager. | `string` | n/a | yes |
| <a name="input_secret_id"></a> [secret\_id](#input\_secret\_id) | (Required) The secret ID. | `any` | n/a | yes |
| <a name="input_secret_manager_iam"></a> [secret\_manager\_iam](#input\_secret\_manager\_iam) | IAM members in {ROLE => [MEMBERS]} format. | `any` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_secret_name"></a> [secret\_name](#output\_secret\_name) | The id of the secret manager. Format: projects/{{project}}/secrets/{{secret\_id}} |
<!-- END_TF_DOCS -->
