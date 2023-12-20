# Terraform Module: Google Service Account IAM

This Terraform module creates IAM bindings for a Google Cloud service account.

## Usage

```hcl
module "sa_iam" {
  source = "path/to/terraform-google-service-account-iam"

  service_account_id = "your-service-account-id"
  roles             = ["roles/iam.serviceAccountUser", "roles/anotherRole"]
  members           = ["user:jane@example.com", "serviceAccount:example@project.iam.gserviceaccount.com"]
}
