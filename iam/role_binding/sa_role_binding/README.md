# Terraform Module: Google Service Account

This Terraform module creates a Google Cloud service account and associates it with specified IAM roles.

## Usage

```hcl
module "gcp_sa" {
  source      = "path/to/terraform-google-service-account"

  account_id   = "my-service-account"
  display_name = "A service account that only Jane can use"
  roles        = ["roles/iam.serviceAccountUser", "roles/anotherRole"]
  members      = ["user:jane@example.com", "serviceAccount:example@project.iam.gserviceaccount.com"]
}
