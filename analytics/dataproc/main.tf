# GCS Bucket
resource "google_storage_bucket" "bucket" {
  project  = var.project_id
  name     = var.dwt_stg_bucket   
  location = var.region   
  force_destroy = true
}

# bucket folders
resource "google_storage_bucket_object" "dwt_bucket_folders" {
  count      = length(var.dwt_bucket_folders)
  name       = var.dwt_bucket_folders[count.index]
  bucket     = google_storage_bucket.bucket.name
  content    = "content"
  depends_on = [google_storage_bucket.bucket]
}

# Object moved to GCS Bucket
# This resource will create object/file in gcs bucket
resource "google_storage_bucket_object" "bucket_object" {
  count   = length(var.dwt_bucket_file)
  name    = var.dwt_bucket_file[count.index]
  bucket  = google_storage_bucket.bucket.name
  source  = var.dwt_file_source_path[count.index]
  lifecycle {
  ignore_changes = [detect_md5hash]
  }
  depends_on = [ google_storage_bucket.bucket , google_storage_bucket_object.dwt_bucket_folders ]

}

resource "google_service_account" "dataproc" {
  account_id   = var.account_id
  display_name = var.display_name
}

resource "google_dataproc_cluster" "mycluster" {
  name                          = var.cluster_name
  region                        = var.region
  labels               = var.labels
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
      service_account        = "sa-cce-iac-database-gh01-nprd@eqx-helix-svc-act-uat.iam.gserviceaccount.com"
      internal_ip_only = true
      service_account_scopes = ["cloud-platform"]
    }
  }
  depends_on = [ google_storage_bucket.bucket , google_storage_bucket_object.dwt_bucket_folders ]
}

# Submit an example pyspark job to a dataproc cluster
resource "google_dataproc_job" "pyspark" {
  region       = var.region
  force_delete = true
  placement {
    cluster_name = google_dataproc_cluster.mycluster.name
  }

  pyspark_config {
    main_python_file_uri = var.script_path
    properties = {
      "spark.logConf" = "true"
    }
  }
}