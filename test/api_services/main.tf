# Test configuration for API Services module
# This configuration demonstrates how to use the API services module

terraform {
  required_version = ">= 0.13"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 4.42, < 5.0"
    }
  }
}

# Configure the Google Cloud Provider
provider "google" {
  project = var.project_id
  region  = var.region
}

# Module under test
module "api_services" {
  source = "../../security/api_services"

  project_id = var.project_id

  services_to_enable = var.services_to_enable

  # Optional configurations
  disable_dependent_services = var.disable_dependent_services
  disable_on_destroy         = var.disable_on_destroy

  timeouts = var.timeouts
}

# Optional: Enable additional services for comprehensive testing
module "additional_api_services" {
  source = "../../security/api_services"

  project_id = var.project_id

  services_to_enable = {
    # Analytics services
    dataflow = "dataflow.googleapis.com"
    dataproc = "dataproc.googleapis.com"
    pubsub   = "pubsub.googleapis.com"

    # Security services
    secretmanager = "secretmanager.googleapis.com"
    kms           = "cloudkms.googleapis.com"

    # Monitoring services
    logging    = "logging.googleapis.com"
    monitoring = "monitoring.googleapis.com"

    # AI/ML services
    aiplatform = "aiplatform.googleapis.com"
    notebooks  = "notebooks.googleapis.com"
  }

  disable_dependent_services = true
  disable_on_destroy         = false

  timeouts = {
    create = "15m"
    update = "15m"
    delete = "15m"
  }
}
