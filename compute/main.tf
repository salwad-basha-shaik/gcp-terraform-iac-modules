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
  key_revocation_action_type = var.key_revocation_action_type

  labels = var.labels

  dynamic "attached_disk" {
    for_each = var.attached_disks
    iterator = config
    content {
      device_name = config.value.name
      mode        = config.value.options.mode
      source      = config.value.disk_type == "attach" ? config.value.source : (
        try(config.value.options.replica_zone, null) != null ?
        try(google_compute_region_disk.disks[config.value.name].self_link, null) :
        try(google_compute_disk.disks[config.value.name].self_link, null)
      )
    }
  }

  boot_disk {
    auto_delete = var.boot_disk_delete
    source = var.boot_disk.source != null ? var.boot_disk.source : null
    initialize_params {
      type  = var.boot_disk.type
      image = var.boot_disk.image
      size  = var.boot_disk.size
     # resource_policies = var.boot_disk.resource_policies
    }
  }

  dynamic "confidential_instance_config" {
      for_each = var.confidential_compute ? [1] : []
      content {
        enable_confidential_compute = true # Only appears when var.confidential_compute is true
      }
    }
  
  dynamic "guest_accelerator" {
    for_each = var.accelerators
    content {
      count = guest_accelerator.value.count
      type  = guest_accelerator.value.type
    }
  }

  dynamic "network_interface" {
    for_each = var.network_interfaces
    iterator = config
    content {
      network    = config.value.network
      subnetwork = config.value.subnetwork
      network_ip = try(config.value.addresses.internal, null)
      nic_type   = try(config.value.nic_type, null)

      dynamic "access_config" {
        for_each = config.value.nat ? [""] : []
        content {
          nat_ip = try(config.value.addresses.external, null)
        }
      }
    }
  }

  service_account {
    scopes = var.service_account_scopes
  }

  metadata = merge(var.metadata, {
      "enable-oslogin"  = "true"
      "enable-osconfig" = "true"
    })

  dynamic "shielded_instance_config" {
  for_each = var.shielded_config == null ? [] : [var.shielded_config]
  content {
    enable_secure_boot          = shielded_instance_config.value.enable_secure_boot
    enable_vtpm                 = shielded_instance_config.value.enable_vtpm
    enable_integrity_monitoring = shielded_instance_config.value.enable_integrity_monitoring
    }
  }

  dynamic "params" {
    # Only include the params block if resource_manager_tags is not an empty map
    for_each = length(keys(var.resource_manager_tags)) > 0 ? [1] : []

    content {
      resource_manager_tags = var.resource_manager_tags
    }
  }

  scheduling {
    automatic_restart   = true
    on_host_maintenance = var.on_host_maintenance
    preemptible         = var.options.preemptible
    provisioning_model  = "STANDARD"
  }

  dynamic "reservation_affinity" {
    for_each = var.reservation_affinity_type != null ? [1] : []
    content {
      type = var.reservation_affinity_type
    }
  }
  tags = var.tags
}

resource "google_compute_region_disk" "disks" {
  for_each = {
    for disk in var.attached_disks :
    disk.name => disk if try(disk.options.replica_zone, null) != null
  }
  project       = var.project_id
  region        = var.region
  replica_zones = [var.zone, each.value.options.replica_zone]
  name          = each.key
  type          = each.value.options.type
  size          = each.value.size
  snapshot      = each.value.disk_type == "snapshot" ? each.value.source : null
  labels = merge(var.labels, {
    disk_name = each.value.name
    disk_type = each.value.options.type
  })
}

resource "google_compute_disk" "disks" {
  for_each = {
    for disk in var.attached_disks :
    disk.name => disk if try(disk.options.replica_zone, null) == null && disk.disk_type != "attach"
  }
  project = var.project_id
  zone    = var.zone
  name    = each.key
  type    = each.value.options.type
  size    = each.value.size
  labels = merge(var.labels, {
    disk_name = each.value.name
    disk_type = each.value.options.type
  })
}
