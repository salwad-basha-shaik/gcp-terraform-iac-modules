<!-- BEGIN_TF_DOCS -->

Here's a GitHub README file for the given Terraform module. This README file provides an overview, setup instructions, and descriptions of each resource included in the module.

README.md
markdown
Copy code
# Terraform Module: GCP Dataform Repository Setup

This Terraform module helps you set up a Google Cloud Platform (GCP) Dataform repository, including the configuration for managing secrets, workflows, and release configuration using **Google Secret Manager** and **Google Dataform**. The module uses the **google-beta** provider to access GCP resources.

## Table of Contents

- [Features](#features)
- [Requirements](#requirements)
- [Usage](#usage)
- [Inputs](#inputs)
- [Outputs](#outputs)
- [Resources](#resources)

## Features

This module provides the following resources:

1. **Google Secret Manager Secret & Version**:
   - Create a secret to store Git authentication tokens for secure access to a remote Git repository.

2. **Google Dataform Repository**:
   - Set up a Dataform repository linked to a remote Git repository.

3. **Google Dataform Repository Release Configuration**:
   - Configure automatic releases for the Dataform repository, including compilation settings.

4. **Google Dataform Repository Workflow Configuration**:
   - Create workflows for automating tasks within the Dataform repository.

5. **Google Service Account**:
   - Create a service account for Dataform with appropriate permissions.

## Requirements

- Terraform version >= 0.13
- Google Cloud SDK installed and configured
- The `google-beta` provider enabled
- Appropriate IAM permissions to create Dataform resources, service accounts, and secret manager entries

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | n/a |
| <a name="provider_google-beta"></a> [google-beta](#provider\_google-beta) | n/a |
| <a name="provider_random"></a> [random](#provider\_random) | n/a |

## Example for Dataform
```hcl
locals {
  project_vars     = read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//storage/dataform?ref=main"
}

include {
  path = "${find_in_parent_folders()}"
}

inputs = {
  gh_secret_id                   = "your-git-secret-id"
  secret_data                    = "your-base64-encoded-secret-data"
  dataform_repository_name       = "my-dataform-repository"
  remote_git_repository_url      = "https://github.com/your-repository-url.git"
  remote_git_repository_branch   = "main"

  # Release configuration variables
  release_config_name            = "dataform-release-config"
  dataform_repository_branch     = "main"
  default_database               = "your_default_database"
  default_schema                 = "your_default_schema"
  assertion_schema               = "your_assertion_schema"

  # Workflow configuration variables
  workflow_name                  = "dataform-workflow"

}

```

## Resources

| Name | Type |
|------|------|
| [google-beta_google_sql_database_instance.default](https://registry.terraform.io/providers/hashicorp/google-beta/latest/docs/resources/google_sql_database_instance) | resource |
| [google_sql_user.root](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/sql_user) | resource |
| [random_string.root_password](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/string) | resource |

## Inputs

Here's the **Inputs** section formatted properly for a README file that can be directly copy-pasted:

### Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `gh_secret_id` | The secret ID for storing Git authentication token. | `string` | n/a | yes |
| `secret_data` | The base64 encoded secret data. | `string` | n/a | yes |
| `dataform_repository_name` | The name for the Dataform repository. | `string` | n/a | yes |
| `remote_git_repository_url` | The URL of the remote Git repository. | `string` | n/a | yes |
| `remote_git_repository_branch` | The default branch of the remote Git repository. | `string` | `"main"` | no |
| `release_config_name` | The name for the release configuration. | `string` | n/a | yes |
| `dataform_repository_branch` | The Git branch for release configuration. | `string` | `"main"` | no |
| `default_database` | The default database for Dataform compilation. | `string` | n/a | yes |
| `default_schema` | The default schema for Dataform compilation. | `string` | n/a | yes |
| `assertion_schema` | The schema for Dataform assertions. | `string` | n/a | yes |
| `workflow_name` | The name of the workflow configuration. | `string` | n/a | yes |

This format uses Markdown tables, making it easy for users to read and copy-paste into their README file.

## Outputs

Dataform Repo ID.
<!-- END_TF_DOCS -->
