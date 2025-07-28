resource "google_compute_instance" "vm_instance" {
  name         = "${var.application}-${var.environment}-vm"
  machine_type = var.instance_type
  zone         = var.zone
  project      = var.project_id

  boot_disk {
    initialize_params {
      image = var.boot_image
      size  = var.boot_disk_size_gb
      type  = var.boot_disk_type
    }
  }

  network_interface {
    network    = var.network
    subnetwork = var.subnetwork

    access_config {
      // Ephemeral public IP
    }
  }

  labels = var.labels
  tags   = var.tags
}
