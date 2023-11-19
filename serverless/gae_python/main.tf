resource "google_service_account" "custom_service_account" {
  project      = var.project_id
  account_id   = var.account_id
  display_name = "App Engine Service Account"
}

resource "google_project_iam_member" "gae_api" {
  for_each = toset(var.roles)
  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.custom_service_account.email}"
}


#resource "google_app_engine_application" "app" {
#  project     = "fresh-fusion-403016"
#  location_id = "us-east1"
#}

resource "google_app_engine_flexible_app_version" "myapp_v1" {
  version_id = var.version_id
  project    = var.project_id
  service    = var.serivce_name
  runtime    = var.runtime
  runtime_api_version    = var.runtime_api_version

  #entrypoint {
  #  shell = "gunicorn -b :$PORT main:app"
  #}

  deployment {
    dynamic "files" {
      for_each = toset(var.files)

      content {
        name       = files.value
        source_url = "https://storage.googleapis.com/${google_storage_bucket.bucket.name}/${files.value}"
      }
    }

    cloud_build_options {
      app_yaml_path = var.app_yaml_path
    }
  }

  liveness_check {
    path = "/"
  }

  readiness_check {
    path = "/"
  }

  env_variables = {
    port = "8080"
  }

  #resources {
  #  cpu = 5
  #  memory_gb = 2
  #  disk_gb = 10
  #}

  network {
    name = var.vnet_name
    subnetwork = var.subnetwork

  }

  automatic_scaling {
    cool_down_period = "180s"
    max_total_instances = var.max_total_instances
    min_total_instances = var.min_total_instances
    cpu_utilization {
      target_utilization = 0.5
    }
  }
  delete_service_on_destroy = true
  service_account = google_service_account.custom_service_account.email
  depends_on = [google_storage_bucket_object.object_app]
}

resource "google_storage_bucket" "bucket" {
  project  = var.project_id
  name     = var.bucket_name
  location = var.location
}

resource "google_storage_bucket_object" "object_app" {
  for_each = toset(var.files)
  name   = each.value
  bucket = google_storage_bucket.bucket.name
  source = "./${each.value}"
}