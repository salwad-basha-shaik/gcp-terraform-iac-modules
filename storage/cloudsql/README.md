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
locals {
  project_vars     = read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//storage/cloudsql?ref=main"
}

include {
  path = "${find_in_parent_folders()}"
}

inputs = {
    db_name        = "mysql-db-v1"
    db_machine_type= "db-f1-micro"
    #db_name          = "my-db-instance"
    project_id       = local.project
    region           = "us-central1"
    #db_machine_type  = "db-n1-standard-2"
    vpc_name         = "ccoe-vpc-test2"
    database_version = "MYSQL_8_0"
    deletion_protection = true
    availability_type = "ZONAL"
    database_flags = [
    {
      name  = "slow_query_log"
      value = "ON"
    },
    {
      name  = "long_query_time"
      value = "10"
    },
  ]
    labels = {
        environment           = "dev"
        owner                 = "ccoe-equinix-com"
        application           = "helix_"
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
