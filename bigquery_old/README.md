# BigQuery Module

This Terraform module allows you to create and manage Google BigQuery resources, including datasets and tables. It is designed to be reusable and configurable through input variables.

## Prerequisites

- Ensure you have Terraform installed on your machine.
- You must have a Google Cloud account and the necessary permissions to create BigQuery resources.
- Set up Google Cloud SDK and authenticate using `gcloud auth login`.

## Usage

To use this module, include it in your Terraform configuration as follows:

```hcl
module "bigquery" {
  source     = "path/to/your/module"
  dataset_id = var.dataset_id
  # Add other variables as needed
}
```

## Input Variables

The following input variables are available for configuration:

- `dataset_id`: (string) The ID of the dataset to create.
- `location`: (string) The geographic location for the dataset.
- `description`: (string) A description of the dataset.

Refer to `variables.tf` for a complete list of input variables and their descriptions.

## Outputs

This module will return the following outputs:

- `dataset_id`: The ID of the created dataset.
- `table_names`: A list of names of the created tables.

Refer to `outputs.tf` for more details on the outputs.

## Examples

Here are some example configurations for using this module:

### Basic Example

```hcl
module "bigquery" {
  source     = "path/to/your/module"
  dataset_id = "my_dataset"
  location   = "US"
  description = "This is my BigQuery dataset."
}
```

### Advanced Example

```hcl
module "bigquery" {
  source     = "path/to/your/module"
  dataset_id = "my_advanced_dataset"
  location   = "EU"
  description = "This dataset is used for advanced analytics."
  # Additional variables can be added here
}
```

## License

This module is licensed under the MIT License. See the LICENSE file for more information.