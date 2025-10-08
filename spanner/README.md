# Google Cloud Spanner Terraform Module

This Terraform module creates a Google Cloud Spanner instance and databases.

## Features

- Creates a Spanner instance with configurable settings
- Supports multiple databases within the instance
- Optional autoscaling configuration
- Configurable encryption with customer-managed keys
- Flexible timeout settings
- Labels support for resource organization

## Usage

### Basic Example

```hcl
module "spanner" {
  source = "./spanner"

  project_id    = "my-project-id"
  instance_name = "my-spanner-instance"
  config        = "regional-us-central1"
  display_name  = "My Spanner Instance"
  num_nodes     = 1

  databases = [
    {
      name = "my-database"
    }
  ]

  labels = {
    environment = "production"
    team        = "backend"
  }
}
```

### Example with Autoscaling and IAM

```hcl
module "spanner_complete" {
  source = "./spanner"

  project_id    = "my-project-id"
  instance_name = "my-complete-instance"
  config        = "regional-us-central1"
  display_name  = "My Complete Spanner Instance"

  autoscaling_config = {
    max_nodes                              = 10
    min_nodes                              = 1
    max_processing_units                   = 4000
    min_processing_units                   = 1000
    high_priority_cpu_utilization_percent = 65
    storage_utilization_percent           = 95
  }

  instance_iam_bindings = [
    {
      role    = "roles/spanner.databaseAdmin"
      members = ["user:admin@example.com", "group:spanner-admins@example.com"]
    }
  ]

  databases = [
    {
      name                = "my-secure-database"
      database_dialect    = "GOOGLE_STANDARD_SQL"
      deletion_protection = true
      encryption_config = {
        kms_key_name = "projects/my-project/locations/us-central1/keyRings/my-ring/cryptoKeys/my-key"
      }
      iam_bindings = [
        {
          role    = "roles/spanner.databaseReader"
          members = ["user:readonly@example.com"]
        },
        {
          role    = "roles/spanner.databaseUser"
          members = ["serviceAccount:app@my-project.iam.gserviceaccount.com"]
          condition = {
            title      = "Time-based access"
            expression = "request.time < timestamp('2025-12-31T23:59:59Z')"
          }
        }
      ]
    }
  ]

  labels = {
    environment = "production"
    team        = "backend"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| project_id | The GCP project ID | `string` | n/a | yes |
| instance_name | The name of the Spanner instance | `string` | n/a | yes |
| config | The config of the Spanner instance (e.g., regional-us-central1) | `string` | n/a | yes |
| display_name | The display name of the Spanner instance | `string` | n/a | yes |
| num_nodes | The number of nodes allocated to this instance | `number` | `null` | no |
| processing_units | The number of processing units allocated to this instance | `number` | `null` | no |
| labels | Labels to apply to the Spanner instance | `map(string)` | `{}` | no |
| autoscaling_config | Autoscaling configuration for the Spanner instance | `object` | `null` | no |
| force_destroy | When deleting a spanner instance, this boolean option will delete all backups | `bool` | `false` | no |
| databases | List of databases to create in the Spanner instance (with IAM bindings) | `list(object)` | `[]` | no |
| instance_iam_bindings | IAM bindings for the Spanner instance | `list(object)` | `[]` | no |
| timeout_create | Timeout for creating resources | `string` | `"20m"` | no |
| timeout_update | Timeout for updating resources | `string` | `"20m"` | no |
| timeout_delete | Timeout for deleting resources | `string` | `"20m"` | no |

## Outputs

| Name | Description |
|------|-------------|
| instance_id | The ID of the Spanner instance |
| instance_name | The name of the Spanner instance |
| instance_state | The current state of the Spanner instance |
| instance_config | The config of the Spanner instance |
| database_ids | The IDs of the created Spanner databases |
| database_names | The names of the created Spanner databases |
| database_states | The states of the created Spanner databases |
| instance_effective_labels | All labels (key/value pairs) present on the instance |
| instance_terraform_labels | The combination of labels configured directly on the resource and default labels |
| database_effective_labels | All labels (key/value pairs) present on each database |
| database_terraform_labels | The combination of labels configured directly on each database and default labels |

## Notes

- You must specify either `num_nodes` or `processing_units`, but not both
- When using autoscaling, you can specify either node-based or processing unit-based limits
- Database deletion protection is enabled by default
- The module supports customer-managed encryption keys (CMEK) for databases
- IAM bindings can be set at both instance and database levels
- Database dialect defaults to `GOOGLE_STANDARD_SQL` but can be set to `POSTGRESQL`
- All timeouts default to 20 minutes but can be customized
- Conditional IAM bindings are supported with CEL expressions

## Requirements

- Terraform >= 0.13
- Google Provider >= 4.0
- Appropriate GCP permissions for Spanner resources

## License

This module is licensed under the MIT License.