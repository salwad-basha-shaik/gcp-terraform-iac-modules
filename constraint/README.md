
## Input Variables

| Name            | Description                                      | Type         | Required |
|-----------------|--------------------------------------------------|--------------|----------|
| org_id          | Organization ID (e.g. `organizations/123456789`) | string       | yes      |
| constraint_name | Custom constraint name (e.g. `custom.requireLabels`) | string   | yes      |
| display_name    | Display name for the constraint                  | string       | yes      |
| description     | Description for the constraint                   | string       | yes      |
| resource_type   | Resource type to enforce (e.g. `storage.googleapis.com/Bucket`) | string | yes |
| method_types    | List of method types (e.g. `[\"CREATE\"]`)        | list(string) | yes      |
| condition       | CEL condition for the constraint                 | string       | yes      |
| action_type     | Action type (usually `DENY`)                     | string       | yes      |

## Output Variables

| Name                | Description               |
|---------------------|--------------------------|
| custom_constraint_id| ID of the custom constraint |

## Example Condition

The example `condition = "size(resource.labels) > 0"` enforces that a resource cannot be created without at least one label.

## Notes

- This module only creates the constraint. **You must separately create an org policy (`google_org_policy_policy`) referencing this constraint to enforce it.**
- Only supported GCP resource types and fields can be used.

## References

- [Google Cloud: Custom org policy constraints](https://cloud.google.com/resource-manager/docs/organization-policy/creating-managing-custom-constraints)
- [Terraform Google Provider: google_org_policy_custom_constraint](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/org_policy_custom_constraint)
