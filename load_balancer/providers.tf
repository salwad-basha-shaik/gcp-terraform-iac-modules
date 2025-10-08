terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.4" # recent provider with latest LB improvements
    }
  }
}

provider "google" {
  project = var.project_id
}
