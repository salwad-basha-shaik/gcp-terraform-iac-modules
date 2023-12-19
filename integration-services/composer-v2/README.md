<!-- BEGIN_TF_DOCS -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | n/a |

## Example
```hcl
locals {
  project_vars     = read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//integration-services/composer-v2?ref=main"
}


include {
  path = find_in_parent_folders()
}

inputs = {
project_id = local.project
region     = "us-central1"

composer_env_name                = "test1"
#composer_service_account         = "sa-cce-iac-database-gh01-nprd@eqx-helix-svc-act-uat.iam.gserviceaccount.com"
#shared_project_id                = ""   # use only when vpc is shared , put the source project id here.
network                          = "ccoe-vpc-test2"
subnetwork                       = "subnet2-1"
pod_ip_allocation_range_name     = "gke-compose-gke-pods"
service_ip_allocation_range_name = "gke-compose-gke-services"
grant_sa_agent_permission        = false
environment_size                 = "ENVIRONMENT_SIZE_SMALL"
scheduler = {
  cpu        = 0.5
  memory_gb  = 1.875
  storage_gb = 1
  count      = 1
}
web_server = {
  cpu        = 0.5
  memory_gb  = 1.875
  storage_gb = 1
}
worker = {
  cpu        = 0.5
  memory_gb  = 1.875
  storage_gb = 1
  min_count  = 1
  max_count  = 3
}
  labels = {
    environment           = "dev"
    owner                 = "ccoe-equinix-com"
    application           = "ccoe"
    costcenter            = "607"
    department            = "ccoe"
    projectname           = local.project
    projectcode           = local.project
    application-role      = "app"
    cloud-service-name    = "gcp"
    data-classification   = "internal"
    data-owner            = "ccoe"
    deployment-date       = "2023-08-03"
    software-version      = "not_applicable"
  }
}
```
## Resources

| Name | Type |
|------|------|
| [google_dataproc_workflow_template.template](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dataproc_workflow_template) | resource |
| [google_storage_bucket.bucket](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_bucket) | resource |
| [google_storage_bucket_object.bucket_object](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_bucket_object) | resource |
| [google_storage_bucket_object.dwt_bucket_folders](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_bucket_object) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_dataproc_wt_name"></a> [dataproc\_wt\_name](#input\_dataproc\_wt\_name) | Dataproc workflow template | `string` | n/a | yes |
| <a name="input_dwt_bucket_file"></a> [dwt\_bucket\_file](#input\_dwt\_bucket\_file) | Object upload to bucket | `list(any)` | n/a | yes |
| <a name="input_dwt_bucket_folders"></a> [dwt\_bucket\_folders](#input\_dwt\_bucket\_folders) | Bucket folders | `list(any)` | n/a | yes |
| <a name="input_dwt_cluster_name"></a> [dwt\_cluster\_name](#input\_dwt\_cluster\_name) | Dataproc workflow template cluster name | `string` | n/a | yes |
| <a name="input_dwt_file_source_path"></a> [dwt\_file\_source\_path](#input\_dwt\_file\_source\_path) | n/a | `list(any)` | n/a | yes |
| <a name="input_dwt_service_account_name"></a> [dwt\_service\_account\_name](#input\_dwt\_service\_account\_name) | Dataproc workflow template service account name | `string` | n/a | yes |
| <a name="input_dwt_stg_bucket"></a> [dwt\_stg\_bucket](#input\_dwt\_stg\_bucket) | n/a | `string` | n/a | yes |
| <a name="input_initialization_action_executable_file"></a> [initialization\_action\_executable\_file](#input\_initialization\_action\_executable\_file) | n/a | `string` | n/a | yes |
| <a name="input_jar_file"></a> [jar\_file](#input\_jar\_file) | n/a | `string` | n/a | yes |
| <a name="input_job_id"></a> [job\_id](#input\_job\_id) | n/a | `string` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Location | `string` | n/a | yes |
| <a name="input_main_python_file"></a> [main\_python\_file](#input\_main\_python\_file) | n/a | `string` | n/a | yes |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | Project id | `string` | n/a | yes |
| <a name="input_subnetwork_name"></a> [subnetwork\_name](#input\_subnetwork\_name) | Dataproc workflow template subnet name | `string` | n/a | yes |

## Outputs

No outputs.
