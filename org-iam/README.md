# IAM Organization IAM Policy Module

This module manages IAM policies for a GCP organization, supporting conditional bindings and audit logging configuration.

## Inputs

| Name           | Description                                                                 | Type         | Default | Required |
|----------------|-----------------------------------------------------------------------------|--------------|---------|----------|
| org_id         | The GCP organization ID                                                     | string       |         | yes      |
| bindings       | List of IAM bindings. Each binding is an object with role, members, and optional condition (title, description, expression). | list(object) | []      | no       |
| audit_configs  | List of audit configs, each with a service and a list of audit_log_configs. Each object must include audit_log_configs, even if empty. | list(object) | []      | no       |

## Example bindings input

```hcl
bindings = [
  {
    role    = "roles/viewer"
    members = ["user:alice@example.com", "user:bob@example.com"]
  },
  {
    role    = "roles/editor"
    members = ["user:carol@example.com"]
    condition = {
      title       = "Expires soon"
      description = "Access expires at end of month"
      expression  = "request.time < timestamp('2025-08-31T23:59:59Z')"
    }
  }
]
```

## Example audit_configs input

```hcl
audit_configs = [
  {
    service = "allServices"
    audit_log_configs = [
      { log_type = "DATA_READ" },
      { log_type = "DATA_WRITE" }
    ]
  },
  {
    service = "iam.googleapis.com"
    audit_log_configs = [
      { log_type = "ADMIN_READ" },
      { log_type = "DATA_WRITE" }
    ]
  }
]
```

## Outputs

| Name              | Description                                 |
|-------------------|---------------------------------------------|
| policy_etag       | The etag of the created IAM policy          |
| policy_id         | The ID of the IAM policy resource           |
| policy_org_id     | The organization ID where the IAM policy applied |
| policy_policy_data| The IAM policy data applied to the organization  |

## Usage with Terragrunt

```hcl
locals {
  bindings = yamldecode(file("${get_terragrunt_dir()}/iam_bindings.yaml")).bindings
  audit_configs = yamldecode(file("${get_terragrunt_dir()}/iam_audit_configs.yaml")).audit_configs
}

inputs = {
  org_id        = "your-gcp-org-id"
  bindings      = local.bindings
  audit_configs = local.audit_configs
}
```

## Notes
- All objects in `audit_configs` must include `audit_log_configs`, even if empty.
- The `condition` block in `bindings` is optional.
- Outputs provide details about the applied IAM policy.