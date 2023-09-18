<!-- BEGIN_TF_DOCS -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | n/a |

## Examples
```hcl
locals {
  project_vars     = read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//storage/artifact_registry?ref=main"
}

include {
  path = find_in_parent_folders()
}

inputs = {
  project_id        = local.project
  location          = "us-central1"
  repository_name   = "test-artifact-repo1"
  repository_format = "DOCKER"
  repository_mode   = "STANDARD_REPOSITORY"
  repository_description = "test-artifact-repo1"
  labels = {
    costcenter   = "607"
    department   = "ccoe"
    projectname  = "ccoe-test-project-module2"
    projectcode  = "ccoe-test-project-module2"
    environment  = "dev"
    application  = "helix"
    application-role = "app"
    cloud-service-name = "gcp"
    data-classification = "internal"
    data-owner  = "owner"
    deployment-date ="12-9-23"
    software-version =""
  }

}

```

## Resources

| Name | Type |
|------|------|
| [google_artifact_registry_repository.artifact](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/artifact_registry_repository) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_kms_key_name"></a> [kms\_key\_name](#input\_kms\_key\_name) | The name of the KMS key to use for encryption. | `any` | `null` | no |
| <a name="input_labels"></a> [labels](#input\_labels) | A set of key/value label pairs to assign to the Artifact Registry repository. | `map(string)` | `null` | no |
| <a name="input_location"></a> [location](#input\_location) | A list of specific zones where Artifact Registry will be created (e.g., ['us-central1-a', 'us-central1-b'] if we select 'us' it will consider as multi regional, if we select 'us-central1-a' it will consider as regional, based on these the location will set). | `any` | n/a | yes |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | The GCP project ID where Artifact Registry will be created. | `any` | n/a | yes |
| <a name="input_repository_description"></a> [repository\_description](#input\_repository\_description) | A description of the Artifact Registry repository. | `any` | n/a | yes |
| <a name="input_repository_format"></a> [repository\_format](#input\_repository\_format) | The format of the repository (e.g., DOCKER, MAVEN). | `any` | n/a | yes |
| <a name="input_repository_mode"></a> [repository\_mode](#input\_repository\_mode) | The mode of the repository (STANDARD, REMOTE, VIRTUAL). | `any` | n/a | yes |
| <a name="input_repository_name"></a> [repository\_name](#input\_repository\_name) | The name of the Artifact Registry repository. | `any` | n/a | yes |
| <a name="immutable_tags"></a> [repository\_name](#input\immutable\tags) | The immutable tags  for  docker  config. | `boolean` | n/a | false |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_repository_name"></a> [repository\_name](#output\_repository\_name) | The name of the created Artifact Registry repository. |

<!-- END_TF_DOCS -->
