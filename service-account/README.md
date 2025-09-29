# Service Account Module

This module creates a Google Cloud Platform (GCP) service account.

## Usage

To use this module, include it in your Terraform configuration:

```hcl
module "service_account" {
  source      = "./path/to/service_account"
  project_id  = var.project_id
  account_id  = var.account_id
  display_name = var.display_name
  description  = var.description
  disabled     = var.disabled
}
```

## YAML Example

```yaml
account_id: my-service-account-test
display_name: My Service Account-test
description: My Service Account-test
```

## Inputs

| Name         | Description                                                        | Type   | Default | Required  |
|--------------|--------------------------------------------------------------------|--------|---------|-----------|
| project_id   | The GCP project ID where the service account will be created       | string | n/a     | Yes       |
| account_id   | The account id that should be used to generate the service account email | string | n/a     | Yes       |
| display_name | The display name for the service account                           | string | ""      | No        |
| description  | The description for the service account                            | string | ""      | No        |
| disabled     | Whether to disable the service account. Defaults to false (enabled)| bool   | false   | No        |

## Outputs

| Name      | Description                                                  |
|-----------|--------------------------------------------------------------|
| email     | The email of the created service account                     |
| unique_id | Unique numerical ID of the service account                    |
| member    | The service account IAM member string (serviceAccount:<email>) | 

## Example

```hcl
module "service_account" {
  source      = "./path/to/service_account"
  project_id  = "your-project-id"
  account_id  = "your-account-id"
  display_name = "My Service Account"
  description  = "This is a service account for my application."
  disabled     = false
}
```

## License

This module is licensed under the MIT License.