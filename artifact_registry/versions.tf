terraform {
  required_version = ">= 0.13"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = ">= 5.0"
    }
  }

  provider_meta "google" {
    module_name = "blueprints/terraform/terraform-google-artifact-registry/v0.3.0"
  }
}
