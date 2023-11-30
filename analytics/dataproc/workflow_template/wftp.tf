# GCS Bucket
resource "google_storage_bucket" "bucket" {
  project  = var.project_id
  name     = var.dwt_stg_bucket   
  location = var.location   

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

resource "google_dataproc_workflow_template" "template" {
  project  = var.project_id
  name     = var.dataproc_wt_name  
  location = var.location
  labels       = var.labels
  placement {
    managed_cluster {
      cluster_name = var.dwt_cluster_name           
      config {
        staging_bucket = google_storage_bucket.bucket.name
        gce_cluster_config {
          internal_ip_only = false
          shielded_instance_config {
            enable_secure_boot          = true
            enable_vtpm                 = true
            enable_integrity_monitoring = true
          }
          service_account = "${var.dwt_service_account_name}@${var.project_id}.iam.gserviceaccount.com"    
          subnetwork      = var.subnetwork_name
        }
        master_config {
          num_instances = 1
          machine_type  = "c2-standard-4"
          disk_config {
            boot_disk_type    = "pd-standard"
            boot_disk_size_gb = 50
          }
        }
        worker_config {
          num_instances = 2
          machine_type  = "c2-standard-4"
          disk_config {
            boot_disk_type    = "pd-standard"
            boot_disk_size_gb = 50
            num_local_ssds    = 0
          }
        }
        software_config {
          image_version = "2.1-ubuntu20"
        }
        endpoint_config {
          enable_http_port_access = true
        }
        initialization_actions {
          executable_file = "gs://${google_storage_bucket.bucket.name}/dataproc_initialization_script/${var.initialization_action_executable_file}"
        }
      }
    }
  }
  jobs {
    step_id = var.job_id 
    pyspark_job {
      main_python_file_uri =  "gs://${google_storage_bucket.bucket.name}/pyspark_code/${var.main_python_file}"
      jar_file_uris        = [ "gs://${google_storage_bucket.bucket.name}/jars/${var.jar_file}"]
      args = var.args 
    }
  }


   depends_on = [google_storage_bucket_object.bucket_object]
}