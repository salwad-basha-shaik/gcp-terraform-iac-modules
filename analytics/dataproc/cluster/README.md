<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 0.13 |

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
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//analytics/dataproc/cluster/?ref=main"
}

include {
  path = find_in_parent_folders()
}     

inputs = {
  project_id    = local.project
  account_id = local.project
  display_name = "sa-name"
  cluster_name = "dataproc-cluster-name-jobtest1"
  region = "us-west1"
  cluster_staging_bucket = "bucket-dataproc-analytics-poc-admin-jobtest44"
  master_num_instances = 1
  master_machine_type = "n1-standard-1"
  master_boot_disk_type = "pd-standard"
  master_boot_disk_size_gb = 50
  worker_count = 2
  worker_machine_type = "n1-standard-1"
  min_cpu_platform = "Intel Broadwell"
  worker_boot_disk_type = "pd-standard"
  worker_boot_disk_size_gb = 50
  worker_num_local_ssds = 0
  preemptible_worker_num_instances = 0
  image_version = "1.5-debian10"
  zone = "us-west1-a"
  subnet_name = "data-platform"
  tags = ["ccoe-vpc-test2-allow-internal-vpc-dataproc"]
  script_path = "gs://bucket-dataproc-analytics-poc-admin-jobtest44/pyspark_code/pyspark_code.py"
  #script_path = ""
  dwt_stg_bucket = "bucket-dataproc-analytics-poc-admin-jobtest44"
  dwt_bucket_folders = ["pyspark_code/", "dataproc_initialization_script/", "jars/"]
  dwt_file_source_path = ["common/pyspark_code.py","common/install_packages.sh"]
  dwt_bucket_file = ["pyspark_code/pyspark_code.py","dataproc_initialization_script/install_packages.sh"]
  labels = {
    costcenter   = "607"
    department   = "ccoe"
    projectname  = local.project
    projectcode  = local.project
    environment  = "dev"
    application  = "helix"
    application-role = "app"
    cloud-service-name = "gcp"
    data-classification = "internal"
    data-owner  = "alkumar"
    deployment-date ="01-8-23"
    software-version ="3-1"
    owner = "alkumar"
  }
}
```

## Resources

| Name | Type |
|------|------|
| [google_dataproc_cluster.mycluster](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dataproc_cluster) | resource |
| [google_service_account.dataproc](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/service_account) | resource |
| [google_storage_bucket.bucket](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_bucket) | resource |
| [google_storage_bucket_object.bucket_object](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_bucket_object) | resource |
| [google_storage_bucket_object.dwt_bucket_folders](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_bucket_object) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_account_id"></a> [account\_id](#input\_account\_id) | Google Cloud Service Account ID | `string` | n/a | yes |
| <a name="input_cluster_name"></a> [cluster\_name](#input\_cluster\_name) | Dataproc Cluster Name | `string` | n/a | yes |
| <a name="input_cluster_staging_bucket"></a> [cluster\_staging\_bucket](#input\_cluster\_staging\_bucket) | Staging Bucket for Dataproc Cluster | `string` | n/a | yes |
| <a name="input_display_name"></a> [display\_name](#input\_display\_name) | Service Account Display Name | `string` | n/a | yes |
| <a name="input_dwt_bucket_file"></a> [dwt\_bucket\_file](#input\_dwt\_bucket\_file) | Object upload to bucket | `list(any)` | n/a | yes |
| <a name="input_dwt_bucket_folders"></a> [dwt\_bucket\_folders](#input\_dwt\_bucket\_folders) | Bucket folders | `list(any)` | n/a | yes |
| <a name="input_dwt_file_source_path"></a> [dwt\_file\_source\_path](#input\_dwt\_file\_source\_path) | n/a | `list(any)` | n/a | yes |
| <a name="input_dwt_stg_bucket"></a> [dwt\_stg\_bucket](#input\_dwt\_stg\_bucket) | n/a | `string` | n/a | yes |
| <a name="input_image_version"></a> [image\_version](#input\_image\_version) | Dataproc Image Version | `string` | n/a | yes |
| <a name="input_labels"></a> [labels](#input\_labels) | A set of key/value label pairs to assign to the project. | <pre>object({<br>    costcenter   = string<br>    department   = string<br>    projectname  = string<br>    projectcode  = string<br>    environment  = string<br>    application  = string<br>    application-role = string<br>    cloud-service-name = string<br>    data-classification = string<br>    data-owner  = string<br>    deployment-date = string<br>    software-version = string<br>    owner = string<br>  })</pre> | n/a | yes |
| <a name="input_master_boot_disk_size_gb"></a> [master\_boot\_disk\_size\_gb](#input\_master\_boot\_disk\_size\_gb) | Master Boot Disk Size (in GB) | `number` | n/a | yes |
| <a name="input_master_boot_disk_type"></a> [master\_boot\_disk\_type](#input\_master\_boot\_disk\_type) | Master Boot Disk Type | `string` | n/a | yes |
| <a name="input_master_machine_type"></a> [master\_machine\_type](#input\_master\_machine\_type) | Master Instance Machine Type | `string` | n/a | yes |
| <a name="input_master_num_instances"></a> [master\_num\_instances](#input\_master\_num\_instances) | Number of Master Instances | `number` | n/a | yes |
| <a name="input_min_cpu_platform"></a> [min\_cpu\_platform](#input\_min\_cpu\_platform) | Minimum CPU Platform for Worker Instances | `string` | n/a | yes |
| <a name="input_preemptible_worker_num_instances"></a> [preemptible\_worker\_num\_instances](#input\_preemptible\_worker\_num\_instances) | Number of Preemptible Worker Instances | `number` | n/a | yes |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | Project id | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | Google Cloud Region | `string` | n/a | yes |
| <a name="input_script_path"></a> [script\_path](#input\_script\_path) | Initialization Script Path | `string` | n/a | yes |
| <a name="input_subnet_name"></a> [subnet\_name](#input\_subnet\_name) | Dataproc Subnetwork Name | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Network tags | `list(string)` | n/a | yes |
| <a name="input_worker_boot_disk_size_gb"></a> [worker\_boot\_disk\_size\_gb](#input\_worker\_boot\_disk\_size\_gb) | Worker Boot Disk Size (in GB) | `number` | n/a | yes |
| <a name="input_worker_boot_disk_type"></a> [worker\_boot\_disk\_type](#input\_worker\_boot\_disk\_type) | Worker Boot Disk Type | `string` | n/a | yes |
| <a name="input_worker_count"></a> [worker\_count](#input\_worker\_count) | Number of Worker Instances | `number` | n/a | yes |
| <a name="input_worker_machine_type"></a> [worker\_machine\_type](#input\_worker\_machine\_type) | Worker Instance Machine Type | `string` | n/a | yes |
| <a name="input_worker_num_local_ssds"></a> [worker\_num\_local\_ssds](#input\_worker\_num\_local\_ssds) | Number of Local SSDs for Worker Instances | `number` | n/a | yes |
| <a name="input_zone"></a> [zone](#input\_zone) | Google Cloud Zone | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_dataproc_cluster_name"></a> [dataproc\_cluster\_name](#output\_dataproc\_cluster\_name) | n/a |