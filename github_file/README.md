# Terraform GitHub File Module

This module creates or updates a file in a GitHub repository.

## Inputs

| Name                | Description                          | Type   | Default | Required |
|---------------------|--------------------------------------|--------|---------|:--------:|
| github_token        | GitHub Personal Access Token         | string | n/a     |   yes    |
| repo_name           | The name of the GitHub repository    | string | n/a     |   yes    |
| file_path           | The path of the file in the repository| string | n/a     |   yes    |
| file_content        | The content to write to the file     | string | n/a     |   yes    |
| commit_message      | The commit message for the update    | string | "Update file content" | no |
| branch              | The branch to update the file in     | string | "main"  | no |

## Outputs

| Name                | Description                          |
|---------------------|--------------------------------------|
| file_url            | The URL of the updated file in the GitHub repository |