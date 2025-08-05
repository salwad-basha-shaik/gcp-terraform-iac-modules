# BigQuery Tables Terraform Module

This Terraform module helps you manage Google BigQuery tables, views, materialized views, external tables, and routines in a flexible and reusable way. It provides a variable-driven approach to define multiple resources with custom configurations, including IAM bindings.

## Features

- Create standard BigQuery tables with custom schema, partitioning, clustering, and labels
- Define views and materialized views with SQL queries and advanced settings
- Manage external tables with flexible external data configuration (CSV, Google Sheets, Hive partitioning, etc.)
- Provision BigQuery routines (stored procedures and functions)
- Configure IAM bindings at the table level
- Modular, DRY, and extensible design

## Usage

```hcl
module "bigquery" {
  source = "./path/to/this/module"

  project_id          = "my-gcp-project"
  tables              = var.tables
  views               = var.views
  materialized_views  = var.materialized_views
  external_tables     = var.external_tables
  routines            = var.routines
  iam_bindings        = var.iam_bindings
  deletion_protection = false
}
```

### Example Input Variables

You can define your BigQuery resources as lists of objects in your root module.

```hcl
variable "tables" {
  default = [
    {
      table_id   = "users"
      schema     = file("${path.module}/schemas/users.json")
      labels     = { environment = "prod" }
      clustering = ["country"]
      time_partitioning = {
        type          = "DAY"
        expiration_ms = "2592000000"
        field         = "created_at"
      }
    }
  ]
}

variable "views" {
  default = [
    {
      view_id        = "active_users"
      query          = "SELECT * FROM users WHERE active = TRUE"
      use_legacy_sql = false
    }
  ]
}
```

See [variables.tf](./variables.tf) for all supported attributes and options.

## Outputs

- `table_names`: List of BigQuery table IDs created by this module.

## Requirements

- [Terraform](https://www.terraform.io/) >= 1.0
- [Google Provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs)

## Resources Created

- `google_bigquery_table` (for tables, views, materialized views, and external tables)
- `google_bigquery_routine`
- `google_bigquery_table_iam_binding`

## Tips & Recommendations

- Use [Terraform workspaces](https://www.terraform.io/docs/language/state/workspaces.html) or variable overrides for different environments.
- Ensure that your project and dataset resources exist before applying this module.
- For complex schemas, consider storing them as JSON files and loading with `file()`.
- For production use, review deletion protection and IAM configuration carefully.

## Contributing

Contributions and suggestions are welcome! Please open issues or pull requests.

## License

MIT License
