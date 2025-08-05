# IAM Project Binding Module

This module manages IAM policies for a GCP project using a YAML file for bindings.

## Usage

1. Define your bindings in a YAML file (`iam_bindings.yaml`):

```yaml
bindings:
  - role: roles/viewer
    members:
      - user:alice@example.com
      - user:bob@example.com
```

2. Use `yamldecode` in your Terragrunt or Terraform configuration:

```hcl
locals {
  bindings = yamldecode(file("${get_terragrunt_dir()}/iam_bindings.yaml")).bindings
}

inputs = include.root.locals.iac_config_for_deployment
```