# API Services Module

This module enables Google Cloud API services in a GCP project.

## Features

- Enable multiple API services simultaneously
- Configurable timeout settings
- Dependency management options
- Input validation for service names and project IDs
- Comprehensive outputs for integration

## Usage

```hcl
module "api_services" {
  source = "./security/api_services"

  project_id = "my-project-id"

  services_to_enable = {
    compute    = "compute.googleapis.com"
    storage    = "storage.googleapis.com"
    bigquery   = "bigquery.googleapis.com"
    cloudsql   = "sqladmin.googleapis.com"
    gke        = "container.googleapis.com"
    monitoring = "monitoring.googleapis.com"
  }

  disable_dependent_services = true
  disable_on_destroy         = false

  timeouts = {
    create = "10m"
    update = "10m"
    delete = "10m"
  }
}
```

## Common API Services

| Service         | API Name                      |
| --------------- | ----------------------------- |
| Compute Engine  | compute.googleapis.com        |
| Cloud Storage   | storage.googleapis.com        |
| BigQuery        | bigquery.googleapis.com       |
| Cloud SQL       | sqladmin.googleapis.com       |
| GKE             | container.googleapis.com      |
| Cloud Functions | cloudfunctions.googleapis.com |
| Cloud Run       | run.googleapis.com            |
| Monitoring      | monitoring.googleapis.com     |
| Logging         | logging.googleapis.com        |

<!-- BEGIN_TF_DOCS -->

## Requirements

| Name      | Version        |
| --------- | -------------- |
| terraform | >= 0.13        |
| google    | >= 4.42, < 5.0 |

## Providers

| Name   | Version        |
| ------ | -------------- |
| google | >= 4.42, < 5.0 |

## Resources

| Name                                                                                                                                  | Type     |
| ------------------------------------------------------------------------------------------------------------------------------------- | -------- |
| [google_project_service.api_services](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_service) | resource |

## Inputs

| Name                       | Description                                                                         | Type                                                                                                             | Default                                               | Required |
| -------------------------- | ----------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------- | :------: |
| project_id                 | Project ID where the API services will be enabled                                   | `string`                                                                                                         | n/a                                                   |   yes    |
| services_to_enable         | Map of API services to enable. Key is for identification, value is the service name | `map(string)`                                                                                                    | n/a                                                   |   yes    |
| disable_dependent_services | Whether to disable dependent services when disabling a service                      | `bool`                                                                                                           | `true`                                                |    no    |
| disable_on_destroy         | Whether to disable the service when the resource is destroyed                       | `bool`                                                                                                           | `false`                                               |    no    |
| timeouts                   | Timeout settings for API service operations                                         | `object({create = optional(string, "20m"), update = optional(string, "20m"), delete = optional(string, "20m")})` | `{"create": "20m", "delete": "20m", "update": "20m"}` |    no    |

## Outputs

| Name             | Description                             |
| ---------------- | --------------------------------------- |
| enabled_services | List of enabled API services            |
| project_id       | Project ID where services were enabled  |
| service_ids      | List of IDs of all enabled API services |

<!-- END_TF_DOCS -->
