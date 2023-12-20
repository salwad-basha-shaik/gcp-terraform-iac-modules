# Terraform Module: Google Service Account IAM

This Terraform module creates IAM bindings for Google Cloud service accounts.

## Usage

```hcl
module "sa_iam" {
  source = "path/to/terraform-google-service-account-iam"

  iam_bindings = [
    {
      service_account_id = google_service_account.sa1.name
      role               = "roles/iam.serviceAccountUser"
      members            = ["user:jane@example.com", "user:bob@example.com"]
    },
    {
      service_account_id = google_service_account.sa2.name
      role               = "roles/anotherRole"
      members            = ["serviceAccount:example@project.iam.gserviceaccount.com"]
    },
    # Add more bindings as needed
  ]
}
