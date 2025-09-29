resource "google_workbench_instance" "instance" {
  name = var.instance_name
  location = var.instance_location
  project = var.project_id

  gce_setup {
    machine_type = var.machine_type 

    shielded_instance_config {
      enable_secure_boot = var.enable_secure_boot
      enable_vtpm = var.enable_vtpm
      enable_integrity_monitoring = var.enable_integrity_monitoring
    }

    dynamic "accelerator_configs" {
    for_each =  var.accelerator_type == "ACCELERATOR_TYPE_UNSPECIFIED" ? [] : [1]
    content {
      type       =  var.accelerator_type
      core_count =  var.accelerator_core_count
    }
   }
    disable_public_ip = var.disable_public_ip
    service_accounts {
      email = var.service_account_email
    }

    boot_disk {
      disk_size_gb  = var.boot_disk_size_gb
    #   disk_type = var.boot_disk_type
    }

    data_disks {
      disk_size_gb = var.data_disk_size_gb
      # disk_type = var.data_disk_type
    }   
    network_interfaces {
      network    = var.network 
      subnet = var.subnet
    }
    metadata = var.metadata
    # metadata = {
    #   terraform = "true"
    #  # enable-idle-shutdown = "true"
    #   idle-timeout-seconds= "16000"
    #   post-startup-script = "gs://post-script/post_startup_script.sh"
    # }
    reservation_affinity {
      consume_reservation_type = var.consume_reservation_type
    }
    enable_ip_forwarding = var.enable_ip_forwarding
    tags = var.tags
  }
  enable_managed_euc = var.enable_managed_euc
  enable_third_party_identity = var.enable_third_party_identity
  disable_proxy_access = var.disable_proxy_access
  instance_owners  = var.instance_owners
  labels =  var.labels

}
