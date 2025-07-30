# GCP Dataform Terraform Module

This module provisions [Google Cloud Dataform](https://cloud.google.com/dataform/docs) resources using Terraform.  
It enables you to automate the creation and management of Dataform repositories, workspaces, and release configurations in your GCP project.

## Features

- Creates a Dataform repository
- Creates a Dataform workspace within the repository
- Creates a Dataform release configuration for deployment

## Usage

```hcl
module "dataform" {
  source     = "path/to/this/module"
  project_id = "your-gcp-project-id"
  region     = "us-central1"
}