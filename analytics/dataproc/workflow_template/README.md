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
  project_vars = read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project      = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//analytics/dataproc/workflow_template?ref=main"
}

include {
  path = find_in_parent_folders()
}

dependency "clusters" {
    config_path = "../cluster"
    mock_outputs = {
      dataproc_cluster_name = "dataproc-cluster-name-jobtest"  # Provide a default value for testing
    }
    mock_outputs_allowed_terraform_commands = ["validate", "plan"]
  }

inputs = {
    project_id    = local.project
    location      = "us-west1"
    dwt_stg_bucket                        = "bucket-dataproc-workflow-d"
    dwt_bucket_folders                    = ["pyspark_code/", "dataproc_initialization_script/", "jars/"]
    dwt_file_source_path                  = ["common/workflow_pyspark_code.py","common/install_packages.sh"]
    dwt_bucket_file                       = ["pyspark_code/workflow_pyspark_code.py","dataproc_initialization_script/install_packages.sh"]
    dataproc_wt_name                      = "dataproc-workflow-template"
    cluster_name                          = dependency.clusters.outputs.dataproc_cluster_name
    dwt_service_account_name              = "workflow-data-extractor-d"
    subnetwork_name                       = "dataproc-subnet01"
    initialization_action_executable_file = "install_packages.sh"
    dwt_job_id                            = "workflow-job"
    main_python_file                      = "workflow_pyspark_code.py"
    jar_file                              = "spark-bigquery-with-dependencies_2.12-0.30.0.jar"
    job_id                                = "workflwtmplt"

    # data_bucket_name                      = "bucket-data-workflow"
    labels = {
      costcenter   = "777"
      department   = "ccoe"
      projectname  = local.project
      projectcode  = local.project
      environment  = "dev"
      application  = "helix"
      application-role = "app"
      cloud-service-name = "gcp"
      data-classification = "internal"
      data-owner  = "alku"
      deployment-date ="01-8-23"
      software-version ="3-1"
      owner = "alku"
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