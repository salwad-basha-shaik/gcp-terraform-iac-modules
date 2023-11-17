## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 0.13 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | n/a |
| <a name="provider_random"></a> [random](#provider\_random) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [google_sql_database_instance.default](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/sql_database_instance) | resource |
| [google_sql_user.root](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/sql_user) | resource |
| [random_string.root_password](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/string) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_availability_type"></a> [availability\_type](#input\_availability\_type) | availability\_type | `any` | n/a | yes |
| <a name="input_database_version"></a> [database\_version](#input\_database\_version) | database\_version | `any` | n/a | yes |
| <a name="input_db_machine_type"></a> [db\_machine\_type](#input\_db\_machine\_type) | The machine type for the SQL instance. | `any` | n/a | yes |
| <a name="input_db_name"></a> [db\_name](#input\_db\_name) | The name of the Google Cloud SQL database instance. | `any` | n/a | yes |
| <a name="input_deletion_protection"></a> [deletion\_protection](#input\_deletion\_protection) | deletion\_protection | `bool` | n/a | yes |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | The Google Cloud project ID where the SQL instance will be created. | `any` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | The GCP region where the SQL instance will be created. | `any` | n/a | yes |
| <a name="input_user_labels"></a> [user\_labels](#input\_user\_labels) | Instance network tags for firewall rule targets. | `map(string)` | n/a | yes |
| <a name="input_vpc_name"></a> [vpc\_name](#input\_vpc\_name) | The name of the VPC network to use for the SQL instance. | `any` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_database_instance_name"></a> [database\_instance\_name](#output\_database\_instance\_name) | n/a |