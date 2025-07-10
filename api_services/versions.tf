terraform {
  required_version = ">= 0.13"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 4.42, < 5.0"
    }
  }

  provider_meta "google" {
    module_name = "ccoe-gcp-iac-modules/api-services/v1.0.0"
  }
}
