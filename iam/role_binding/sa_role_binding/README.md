# Terraform Module: Google Service Account IAM

This Terraform module creates IAM bindings for a Google Cloud service account.

## Usage

```hcl
module "sa_iam" {
  source = "path/to/terraform-google-service-account-iam"

  service_account_id = "your-service-account-id"

  iam_bindings = [
    {
      role    = "roles/iam.serviceAccountUser"
      members = ["user:jane@example.com", "user:bob@example.com"]
    },
    {
      role    = "roles/anotherRole"
      members = ["serviceAccount:example@project.iam.gserviceaccount.com"]
    },
    # Add more bindings as needed
  ]
}
