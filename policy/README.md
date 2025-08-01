# GCP Org/Folder/Project Policy Terraform Module

This Terraform module allows you to create and manage Google Cloud Platform (GCP) Organization, Folder, or Project-level org policies using a single, reusable module.

## Features

- Assign policies at **organization**, **folder**, or **project** level.
- Supports `allow`, `deny`, `enforce`, `inherit`, and `reset` options.
- Easily specify any [GCP Org Policy constraint](https://cloud.google.com/resource-manager/docs/organization-policy/org-policy-constraints).
- Designed to work with [Terragrunt](https://terragrunt.gruntwork.io/) or standalone Terraform.

---

## Usage

<details>
  <summary>Organization-level Policy Example</summary>

module "org_policy_example" {
source = "./gcp_policy_module"

policy_scope = "organization"
org_id = "123456789012"
constraint = "constraints/compute.requireOsLogin"
enforce = true
}

text
</details>

<details>
  <summary>Folder-level Policy Example</summary>

module "folder_policy_example" {
source = "./gcp_policy_module"

policy_scope = "folder"
folder_id = "345678901234"
constraint = "constraints/compute.vmExternalIpAccess"
denied_values = ["all"]
}

text
</details>

<details>
  <summary>Project-level Policy Example</summary>

module "project_policy_example" {
source = "./gcp_policy_module"
policy_scope = "project"
project_id = "my-sample-project"
constraint = "constraints/iam.disableServiceAccountKeyCreation"
enforce = true
inherit_from_parent = false
}

text
</details>

---

## Inputs

| Name                   | Description                                                          | Type         | Default   | Required |
|------------------------|----------------------------------------------------------------------|--------------|-----------|----------|
| policy_scope           | Scope at which to enforce ("organization", "folder", or "project")   | string       |           | yes      |
| org_id                 | Organization ID (if `policy_scope` is "organization")                | string       | null      | if org   |
| folder_id              | Folder ID (if `policy_scope` is "folder")                            | string       | null      | if folder|
| project_id             | Project ID (if `policy_scope` is "project")                          | string       | null      | if project|
| constraint             | Org Policy constraint (e.g. `constraints/compute.requireOsLogin`)    | string       |           | yes      |
| allowed_values         | List of allowed values                                               | list(string) | []        | no       |
| denied_values          | List of denied values                                                | list(string) | []        | no       |
| enforce                | Set to true to enforce the constraint                                | bool         | null      | no       |
| allow_all              | Set to true to allow all                                             | bool         | null      | no       |
| deny_all               | Set to true to deny all                                              | bool         | null      | no       |
| etag                   | Policy etag                                                          | string       | null      | no       |
| inherit_from_parent    | Whether to inherit parent policy                                     | bool         | false     | no       |
| reset                  | Set to true to reset the policy                                      | bool         | false     | no       |

---

## Output

| Name         | Description                  |
|--------------|-----------------------------|
| policy_id    | ID of the created org policy|

---

## Notes

- Provide only the relevant ID (`org_id`, `folder_id`, or `project_id`) based on the selected `policy_scope`.
- You can find the full list of constraints [here](https://cloud.google.com/resource-manager/docs/organization-policy/org-policy-constraints).

---

## License

MIT