terraform {
  required_version = ">= 1.3"
  required_providers {

    google = {
      source  = "hashicorp/google"
      version = ">= 5.14, < 7"
    }

    google-beta = {
      source  = "hashicorp/google-beta"
      version = ">= 5.14, < 7"
    }
  }

  provider_meta "google" {
    module_name = "blueprints/terraform/terraform-google-composer:create_environment_v2/v6.2.0"
  }

  provider_meta "google-beta" {
    module_name = "blueprints/terraform/terraform-google-composer:create_environment_v2/v6.2.0"
  }

}
