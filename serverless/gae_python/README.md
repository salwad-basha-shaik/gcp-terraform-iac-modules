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
| [google_app_engine_flexible_app_version.myapp_v1](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/app_engine_flexible_app_version) | resource |
| [google_project_iam_member.gae_api](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_iam_member) | resource |
| [google_service_account.custom_service_account](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/service_account) | resource |
| [google_storage_bucket.bucket](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_bucket) | resource |
| [google_storage_bucket_object.object_app](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_bucket_object) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_account_id"></a> [account\_id](#input\_account\_id) | Google Cloud Service Account ID | `string` | n/a | yes |
| <a name="input_app_yaml_path"></a> [app\_yaml\_path](#input\_app\_yaml\_path) | Path to app.yaml file | `string` | n/a | yes |
| <a name="input_bucket_name"></a> [bucket\_name](#input\_bucket\_name) | Google Cloud Storage bucket name | `string` | n/a | yes |
| <a name="input_files"></a> [files](#input\_files) | Map of files to upload to the storage bucket | `list(string)` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Google Cloud Storage bucket location | `string` | n/a | yes |
| <a name="input_max_total_instances"></a> [max\_total\_instances](#input\_max\_total\_instances) | Max total instances for automatic scaling | `number` | n/a | yes |
| <a name="input_min_total_instances"></a> [min\_total\_instances](#input\_min\_total\_instances) | Min total instances for automatic scaling | `number` | n/a | yes |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | Google Cloud Project ID | `string` | n/a | yes |
| <a name="input_roles"></a> [roles](#input\_roles) | roles | `list(string)` | n/a | yes |
| <a name="input_runtime"></a> [runtime](#input\_runtime) | App Engine runtime | `string` | n/a | yes |
| <a name="input_runtime_api_version"></a> [runtime\_api\_version](#input\_runtime\_api\_version) | App Engine runtime API version | `string` | n/a | yes |
| <a name="input_serivce_name"></a> [serivce\_name](#input\_serivce\_name) | App Engine service name | `string` | n/a | yes |
| <a name="input_subnetwork"></a> [subnetwork](#input\_subnetwork) | Google Cloud Storage bucket location | `string` | n/a | yes |
| <a name="input_version_id"></a> [version\_id](#input\_version\_id) | App Engine version ID | `string` | n/a | yes |
| <a name="input_vnet_name"></a> [vnet\_name](#input\_vnet\_name) | Google Cloud Storage bucket location | `string` | n/a | yes |

## Outputs

No outputs.
<!-- END_TF_DOCS -->