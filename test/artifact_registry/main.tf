terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 4.42"
    }
  }

  backend "local" {}
}

provider "google" {
  project = var.project_id
  region  = var.location
}

module "test_repo" {
  source = "../../artifact_registry/"

  project_id             = var.project_id
  location               = var.location
  repository_name        = "test-artifact-registry"
  repository_format      = "DOCKER"
  repository_mode        = "STANDARD_REPOSITORY"
  repository_description = "Test Artifact Registry"
  labels = {
    costcenter  = "607"
    department  = "ccoe"
    environment = "test"
  }
}

output "repository_name" {
  value = module.test_repo.repository_name
}
