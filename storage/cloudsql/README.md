<!-- BEGIN_TF_DOCS -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | n/a |
| <a name="provider_google-beta"></a> [google-beta](#provider\_google-beta) | n/a |
| <a name="provider_random"></a> [random](#provider\_random) | n/a |

## Example for SQL server
```hcl
With allocated ip range for cloud sql enterprise:

locals {
  project_vars = can(file("${get_terragrunt_dir()}/project.hcl")) ? read_terragrunt_config("project.hcl") : read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//storage/cloudsql?ref=sql_2"
}

include {
  path = find_in_parent_folders()
}


inputs = {
  project_id          = local.project
  db_name             = "db-test-123"
  db_machine_type     = "db-custom-1-3840"
  region              = "us-west1"
  vpc_id              = "projects/nonprod-shared-l2/global/networks/eqx-nonprod"
  allocated_ip_range = "ds-mvue-poc-postgresql"
  database_version    = "POSTGRES_13"
  availability_type   = "ZONAL"
  deletion_protection = true
  #binary_log_enable   = false

  labels = {
    costcenter   = "607"
    department   = "ccoe"
    projectname  = local.project
    projectcode  = local.project
    environment  = "dev"
    application  = "test"
    application-role = ""
    cloud-service-name = "gcp"
    data-classification = "internal"
    data-owner  = "dsubbaian"
    deployment-date = "30-06-2025"
    software-version = "na"
  }
}


for cloud sql enterprise plus:

locals {
  project_vars = can(file("${get_terragrunt_dir()}/project.hcl")) ? read_terragrunt_config("project.hcl") : read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//storage/cloudsql?ref=sql_2"
}

include {
  path = find_in_parent_folders()
}


inputs = {
  project_id          = local.project
  db_name             = "db-test-sql-plus"
  edition = "ENTERPRISE_PLUS"
  db_machine_type     = "db-perf-optimized-N-2"
  region              = "us-west1"
  vpc_id              = "projects/nonprod-shared-l2/global/networks/eqx-nonprod"
  allocated_ip_range = "ds-mvue-poc-postgresql"
  database_version    = "POSTGRES_13"
  availability_type   = "ZONAL"
  deletion_protection = true
  #binary_log_enable   = false

  labels = {
    costcenter   = "607"
    department   = "ccoe"
    projectname  = local.project
    projectcode  = local.project
    environment  = "dev"
    application  = "test"
    application-role = ""
    cloud-service-name = "gcp"
    data-classification = "internal"
    data-owner  = "dsubbaian"
    deployment-date = "30-06-2025"
    software-version = "na"
  }
}





```

## Resources

| Name | Type |
|------|------|
| [google-beta_google_sql_database_instance.default](https://registry.terraform.io/providers/hashicorp/google-beta/latest/docs/resources/google_sql_database_instance) | resource |
| [google_sql_user.root](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/sql_user) | resource |
| [random_string.root_password](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/string) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_availability_type"></a> [availability\_type](#input\_availability\_type) | availability\_type | `any` | n/a | yes |
| <a name="input_database_flags"></a> [database\_flags](#input\_database\_flags) | A map of database flags with their names and values | <pre>list(object({<br>    name  = string<br>    value = any<br>  }))</pre> | n/a | yes |
| <a name="input_database_version"></a> [database\_version](#input\_database\_version) | database\_version | `any` | n/a | yes |
| <a name="input_db_machine_type"></a> [db\_machine\_type](#input\_db\_machine\_type) | The machine type for the SQL instance. | `any` | n/a | yes |
| <a name="input_db_name"></a> [db\_name](#input\_db\_name) | The name of the Google Cloud SQL database instance. | `any` | n/a | yes |
| <a name="input_deletion_protection"></a> [deletion\_protection](#input\_deletion\_protection) | deletion\_protection | `bool` | n/a | yes |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | The Google Cloud project ID where the SQL instance will be created. | `any` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | The GCP region where the SQL instance will be created. | `any` | n/a | yes |
| <a name="input_user_labels"></a> [user\_labels](#input\_user\_labels) | user\_labels | `map(string)` | n/a | yes |
| <a name="input_vpc_name"></a> [vpc\_name](#input\_vpc\_name) | The name of the VPC network to use for the SQL instance. | `any` | n/a | yes |

## Outputs

No outputs.
<!-- END_TF_DOCS -->
