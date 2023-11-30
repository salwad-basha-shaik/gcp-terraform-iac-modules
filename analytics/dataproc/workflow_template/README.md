<!-- BEGIN_TF_DOCS -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | n/a |

## Modules

No modules.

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