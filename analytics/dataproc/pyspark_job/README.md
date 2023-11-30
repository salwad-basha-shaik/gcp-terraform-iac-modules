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
| [google_dataproc_job.pyspark](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dataproc_job) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_cluster_name"></a> [cluster\_name](#input\_cluster\_name) | Dataproc Cluster Name | `string` | n/a | yes |
| <a name="input_pyspark_jobs"></a> [pyspark\_jobs](#input\_pyspark\_jobs) | Additional Variables for PySpark Jobs | <pre>list(object({<br>    main_python_file_uri = string<br>  }))</pre> | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | Google Cloud Region | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_dataproc_cluster_name"></a> [dataproc\_cluster\_name](#output\_dataproc\_cluster\_name) | n/a |