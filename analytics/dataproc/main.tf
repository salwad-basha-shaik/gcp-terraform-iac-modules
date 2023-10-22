resource "google_service_account" "dataproc" {
  account_id   = var.account_id
  display_name = var.display_name
}

resource "google_dataproc_cluster" "mycluster" {
  name                          = var.cluster_name
  region                        = var.region
  labels                        = var.labels
  cluster_config {
    staging_bucket = var.cluster_staging_bucket

    master_config {
      num_instances = var.master_num_instances
      machine_type  = var.master_machine_type
      disk_config {
        boot_disk_type    = var.master_boot_disk_type
        boot_disk_size_gb = var.master_boot_disk_size_gb
      }
    }

    worker_config {
      num_instances = var.worker_count
      machine_type  = var.worker_machine_type
      min_cpu_platform = var.min_cpu_platform
      disk_config {
        boot_disk_type    = var.worker_boot_disk_type
        boot_disk_size_gb = var.worker_boot_disk_size_gb
        num_local_ssds    = var.worker_num_local_ssds
      }
    }

    preemptible_worker_config {
      num_instances = var.preemptible_worker_num_instances
    }

    software_config {
      image_version = var.image_version
      override_properties = {
        "dataproc:dataproc.allow.zero.workers" = "true"
      }
    }

    gce_cluster_config {
      zone = var.zone
      tags                  = var.tags
      subnetwork             = var.subnet_name
      #service_account        = google_service_account.dataproc.email
      service_account_scopes = ["cloud-platform"]
    }

    initialization_action {
      script      = var.script_path
      timeout_sec = 500
    }
  }
}