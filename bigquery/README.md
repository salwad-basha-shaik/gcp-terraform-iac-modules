# Google BigQuery Dataset Terraform Module

This Terraform module creates and manages a Google BigQuery dataset with flexible configuration options, including IAM bindings, encryption, labels, and lifecycle controls.

## Features

- Creates a BigQuery dataset with customizable properties.
- Supports custom labels and environments.
- Optional encryption using a customer-managed key (CMEK).
- Configurable IAM bindings for fine-grained access control.
- Table and partition expiration settings.
- Deletion protection and dataset/table lifecycle options.

## Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 0.13
- Google Cloud account with BigQuery admin permissions.
- [Google Cloud SDK](https://cloud.google.com/sdk/docs/install) for authentication.

Authenticate using:

```sh
gcloud auth application-default login
```

## Providers

```hcl
provider "google" {
  project = "<PROJECT_ID>"
  region  = "<REGION>"
}
```

## Usage

```hcl
module "bigquery_dataset" {
  source      = "path/to/your/module"
  dataset_id  = "my_dataset"
  project_id  = "<PROJECT_ID>"
  location    = "US"
  description = "This is my BigQuery dataset."

  dataset_name    = "My Dataset"
  environment     = "dev"
  delete_contents_on_destroy = true

  dataset_labels = {
    team = "analytics"
    cost_center = "1234"
  }

  encryption_key = null # or "projects/.../locations/.../keyRings/.../cryptoKeys/..."

  iam_bindings = [
    {
      role    = "roles/bigquery.dataOwner"
      members = [
        "user:example@example.com",
        "group:analytics@example.com"
      ]
    }
  ]
}
```

## Input Variables

| Name                              | Type           | Description                                         | Default | Required |
| --------------------------------- | -------------- | --------------------------------------------------- | ------- | :------: |
| `dataset_id`                      | `string`       | Unique ID for the dataset being provisioned.        |         |   Yes    |
| `dataset_name`                    | `string`       | Friendly name for the dataset.                      | `null`  |    No    |
| `description`                     | `string`       | Description for the dataset.                        | `null`  |    No    |
| `location`                        | `string`       | Geographic location (`US`, `EU`, etc.).             | `"US"`  |    No    |
| `project_id`                      | `string`       | GCP project ID where the dataset is created.        |         |   Yes    |
| `delete_contents_on_destroy`      | `bool`         | Delete all tables when destroying the dataset.      | `null`  |    No    |
| `deletion_protection`             | `bool`         | Prevent deletion of table resources.                | `false` |    No    |
| `default_table_expiration_ms`     | `number`       | Default table expiration in milliseconds.           | `null`  |    No    |
| `default_partition_expiration_ms` | `number`       | Default partition expiration for tables in ms.      | `null`  |    No    |
| `max_time_travel_hours`           | `number`       | Time travel window in hours.                        | `null`  |    No    |
| `storage_billing_model`           | `string`       | Storage billing model: `"LOGICAL"` or `"PHYSICAL"`. | `null`  |    No    |
| `encryption_key`                  | `string`       | KMS encryption key resource ID.                     | `null`  |    No    |
| `dataset_labels`                  | `map(string)`  | Key-value map of labels to assign to the dataset.   | `{}`    |    No    |
| `environment`                     | `string`       | Deployment environment (e.g., dev, prod).           | `"dev"` |    No    |
| `iam_bindings`                    | `list(object)` | List of IAM bindings (`role`, `members`).           |         |   Yes    |

## Output Variables

| Name           | Description                       |
| -------------- | --------------------------------- |
| `dataset_id`   | The ID of the created dataset.    |
| `dataset_name` | The friendly name of the dataset. |

## IAM Example

To grant dataset-level roles:

```hcl
iam_bindings = [
  {
    role    = "roles/bigquery.dataViewer"
    members = ["user:alice@example.com"]
  },
  {
    role    = "roles/bigquery.dataEditor"
    members = ["group:editors@example.com"]
  }
]
```

## Notes

- For a full list of BigQuery dataset options, see the [Terraform Google Provider docs](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/bigquery_dataset).
- The module merges your `dataset_labels` with the `environment` label automatically.

## License

This module is licensed under the Apache 2.0 License. See the LICENSE file for details.
