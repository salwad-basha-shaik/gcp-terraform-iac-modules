<!-- BEGIN_TF_DOCS -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | n/a |

## Example
```hcl
# terraform/pyspark-jobs/terragrunt.hcl

locals {
  project_vars = read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project      = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//analytics/dataproc/pyspark_job?ref=main"
}

include {
  path = find_in_parent_folders()
}

# Other Terragrunt and module configurations for PySpark jobs...

dependency "clusters" {
    config_path = "../cluster"
    mock_outputs = {
      dataproc_cluster_name = "dataproc-cluster-name-jobtest"  # Provide a default value for testing
    }
    mock_outputs_allowed_terraform_commands = ["validate", "plan"]
  }

inputs = {
  region = "us-west1"  # Replace with your actual region
  cluster_name = dependency.clusters.outputs.dataproc_cluster_name
  pyspark_jobs = [
    {
      main_python_file_uri = "gs://bucket-dataproc-analytics-poc-admin-jobtest44/pyspark_code/pyspark_code.py",
    },
    {
      main_python_file_uri = "gs://bucket-dataproc-analytics-poc-admin-jobtest44/pyspark_code/pyspark_code.py",
    },
    {
      main_python_file_uri = "gs://bucket-dataproc-analytics-poc-admin-jobtest44/pyspark_code/pyspark_code.py",
    },
    {
      main_python_file_uri = "gs://bucket-dataproc-analytics-poc-admin-jobtest44/pyspark_code/pyspark_code.py",
    },    
    # Add more PySpark jobs as needed
  ]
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
| [google_dataproc_job.pyspark](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dataproc_job) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_cluster_name"></a> [cluster\_name](#input\_cluster\_name) | Dataproc Cluster Name | `string` | n/a | yes |
| <a name="input_pyspark_jobs"></a> [pyspark\_jobs](#input\_pyspark\_jobs) | Additional Variables for PySpark Jobs | <pre>list(object({<br>    main_python_file_uri = string<br>  }))</pre> | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | Google Cloud Region | `string` | n/a | yes |

## Outputs

No outputs.