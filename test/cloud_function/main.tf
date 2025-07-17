# Test configuration for Cloud Function module
# This configuration demonstrates how to use the Cloud Function module

terraform {
  required_version = ">= 1.3"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "< 5.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "< 5.0"
    }
  }
}

# Configure the Google Cloud Provider
provider "google" {
  project = var.project_id
  region  = var.region
}

provider "google-beta" {
  project = var.project_id
  region  = var.region
}

# Test 1: Basic HTTP Cloud Function with Cloud Storage source
module "http_function_storage" {
  source = "../../serverless/cloud_function"

  project_id        = var.project_id
  function_name     = "${var.function_name_prefix}-http-storage"
  function_location = var.function_location
  description       = "Test HTTP function with Cloud Storage source"
  runtime           = var.runtime
  entrypoint        = var.entrypoint

  storage_source = {
    bucket     = var.source_bucket
    object     = var.source_object
    generation = null
  }

  service_config = {
    max_instance_count    = 10
    min_instance_count    = 0
    available_cpu         = "0.167"
    available_memory      = "256M"
    timeout_seconds       = 60
    runtime_env_variables = var.env_variables
    ingress_settings      = "ALLOW_ALL"
  }

  labels = var.labels

  members = {
    invokers = var.function_invokers
  }
}

# Test 2: Event-driven Cloud Function with Pub/Sub trigger
module "event_function_pubsub" {
  source = "../../serverless/cloud_function"

  project_id        = var.project_id
  function_name     = "${var.function_name_prefix}-event-pubsub"
  function_location = var.function_location
  description       = "Test event-driven function with Pub/Sub trigger"
  runtime           = var.runtime
  entrypoint        = var.entrypoint

  storage_source = {
    bucket     = var.source_bucket
    object     = var.source_object
    generation = null
  }

  event_trigger = {
    event_type            = "google.cloud.pubsub.topic.v1.messagePublished"
    service_account_email = var.function_service_account
    pubsub_topic          = var.pubsub_topic
    retry_policy          = "RETRY_POLICY_RETRY"
  }

  service_config = {
    max_instance_count    = 100
    min_instance_count    = 1
    available_cpu         = "1"
    available_memory      = "512M"
    timeout_seconds       = 300
    runtime_env_variables = var.env_variables
    service_account_email = var.function_service_account
  }

  labels = var.labels

  members = {
    developers = var.function_developers
  }
}

# Test 3: Cloud Function with Cloud Source Repository
module "function_repo_source" {
  source = "../../serverless/cloud_function"

  project_id        = var.project_id
  function_name     = "${var.function_name_prefix}-repo-source"
  function_location = var.function_location
  description       = "Test function with Cloud Source Repository"
  runtime           = var.runtime
  entrypoint        = var.entrypoint

  repo_source = {
    project_id  = var.project_id
    repo_name   = var.repo_name
    branch_name = var.branch_name
    dir         = var.source_dir
  }

  service_config = {
    max_instance_count = 50
    min_instance_count = 0
    available_cpu      = "0.333"
    available_memory   = "1Gi"
    timeout_seconds    = 120
    vpc_connector      = var.vpc_connector
    ingress_settings   = "ALLOW_INTERNAL_ONLY"
  }

  build_env_variables = var.build_env_variables

  labels = var.labels
}

# Test 4: Function with Secret Manager integration
module "function_with_secrets" {
  source = "../../serverless/cloud_function"

  project_id        = var.project_id
  function_name     = "${var.function_name_prefix}-with-secrets"
  function_location = var.function_location
  description       = "Test function with Secret Manager integration"
  runtime           = var.runtime
  entrypoint        = var.entrypoint

  storage_source = {
    bucket     = var.source_bucket
    object     = var.source_object
    generation = null
  }

  service_config = {
    max_instance_count           = 20
    min_instance_count           = 0
    available_cpu                = "0.167"
    available_memory             = "256M"
    timeout_seconds              = 60
    service_account_email        = var.function_service_account
    runtime_env_variables        = var.env_variables
    runtime_secret_env_variables = var.secret_env_variables
    secret_volumes               = var.secret_volumes
  }

  labels = var.labels

  members = {
    invokers   = var.function_invokers
    developers = var.function_developers
  }
}
