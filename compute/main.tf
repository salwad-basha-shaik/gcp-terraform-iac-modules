resource "google_compute_instance" "vm" {
  project                   = var.project_id
  zone                      = var.zone
  name                      = var.instance_name
  hostname                  = var.hostname
  description               = var.description
  machine_type              = var.instance_type
  min_cpu_platform          = var.min_cpu_platform
  can_ip_forward            = var.can_ip_forward
  allow_stopping_for_update = var.options.allow_stopping_for_update
  deletion_protection       = var.options.deletion_protection
  enable_display            = var.enable_display

  labels = merge(var.labels, var.resource_manager_tags, {
    management = "equinix_managed"
    created_by = "ccoe-iac"
  })

  dynamic "attached_disk" {
    for_each = var.attached_disks
    iterator = config
    content {
      device_name = config.value.name
      mode        = config.value.options.mode
      source      = try(google_compute_region_disk.disks[config.value.name].self_link, google_compute_disk.disks[config.value.name].name, config.value.source)
    }
  }

  boot_disk {
    auto_delete = var.boot_disk_delete
    initialize_params {
      type  = var.boot_disk.type
      image = var.boot_disk.image
      size  = var.boot_disk.size
      #resource_policies = var.boot_disk.resource_policies
    }
  }

  confidential_instance_config {
    enable_confidential_compute = var.confidential_compute
  }

  dynamic "network_interface" {
    for_each = var.network_interfaces
    iterator = config
    content {
      network    = config.value.network
      subnetwork = config.value.subnetwork
      network_ip = try(config.value.addresses.internal, null)

      dynamic "access_config" {
        for_each = config.value.nat ? [""] : []
        content {
          nat_ip = try(config.value.addresses.external, null)
        }
      }
    }
  }

  service_account {
    email  = var.service_account_email
    scopes = var.service_account_scopes
  }

  metadata = {
    "enable-oslogin"  = "true"
    "enable-osconfig" = "true"
  }

  shielded_instance_config {
    enable_secure_boot          = var.shielded_config.enable_secure_boot
    enable_vtpm                 = var.shielded_config.enable_vtpm
    enable_integrity_monitoring = var.shielded_config.enable_integrity_monitoring
    key_revocation_action_type  = var.shielded_config.key_revocation_action_type
  }

  scheduling {
    automatic_restart   = true
    on_host_maintenance = "MIGRATE"
    preemptible         = var.options.preemptible
    provisioning_model  = "STANDARD"
  }

  reservation_affinity {
    type = "ANY_RESERVATION"
  }

  lifecycle {
    ignore_changes = [
      metadata,
      labels,
      terraform_labels,
      network_interface[0].network_ip,
      network_interface[0].access_config,
      network_interface[0].name,
      network_interface[0].subnetwork_project,
      network_interface[0].stack_type,
      network_interface[0].internal_ipv6_prefix_length,
      network_interface[0].ipv6_address,
      network_interface[0].network_attachment,
      cpu_platform,
      label_fingerprint,
      metadata_fingerprint,
      tags_fingerprint,
      boot_disk[0].device_name,
      boot_disk[0].disk_encryption_key_sha256,
      boot_disk[0].kms_key_self_link,
      boot_disk[0].initialize_params[0].labels,
      boot_disk[0].initialize_params[0].provisioned_iops,
      boot_disk[0].initialize_params[0].provisioned_throughput,
      boot_disk[0].initialize_params[0].architecture,
      boot_disk[0].initialize_params[0].snapshot,
      boot_disk[0].guest_os_features,
      guest_accelerator,
      service_account[0].email,
    ]
  }
}