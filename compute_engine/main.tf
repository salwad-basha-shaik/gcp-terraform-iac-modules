# provider "google" {
# project = var.project_id
# region  = var.region
# zone    = var.zone
# alias  = "root"
# }

resource "google_compute_instance" "vm_instance" {
  name         = var.instance_name
  machine_type = var.instance_type
  zone         = var.zone
  labels       = merge(var.labels, {
    management = "equnix_managed"
    created_by = "ccoe-iac"
  })
  can_ip_forward            = var.can_ip_forward
  deletion_protection       = var.options.deletion_protection
  enable_display            = var.enable_display
  min_cpu_platform          = var.min_cpu_platform
  metadata = {
    "enable-oslogin"  = "true"
    "enable-osconfig" = "true"
  }

  boot_disk {
    auto_delete = var.boot_disk_delete
    initialize_params {
      image = var.boot_disk.image
      type  = var.boot_disk.type
      size  = var.boot_disk.size
    }
  }

  dynamic "attached_disk" {
    for_each = var.attached_disks
    iterator = disk
    content {
      device_name = disk.value.name
      mode        = disk.value.options.mode
      source      = try(google_compute_region_disk.disks[disk.value.name].self_link, google_compute_disk.disks[disk.value.name].name)
    }
  }

  dynamic "confidential_instance_config" {
    for_each = var.confidential_compute ? [1] : []
    content {
      enable_confidential_compute = true
    }
  }

  # NETWORK INTERFACE - PRIVATE ONLY, no external IP
  dynamic "network_interface" {
    for_each = var.network_interfaces
    iterator = nic
    content {
      network    = nic.value.network
      subnetwork = nic.value.subnetwork

      # Only create access_config if nat = true
      dynamic "access_config" {
        for_each = nic.value.nat ? [1] : []
        content {}
      }

      network_ip = try(nic.value.addresses.internal, null)
    }
  }

  service_account {
    scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }

  dynamic "shielded_instance_config" {
    for_each = var.shielded_config != null ? [var.shielded_config] : []
    iterator = shield
    content {
      enable_secure_boot          = shield.value.enable_secure_boot
      enable_vtpm                 = shield.value.enable_vtpm
      enable_integrity_monitoring = shield.value.enable_integrity_monitoring
    }
  }
}

resource "google_compute_disk" "disks" {
  for_each = {
    for disk in var.attached_disks :
    disk.name => disk if try(disk.options.replica_zone, null) == null
  }
  project  = var.project_id
  zone     = var.zone
  name     = each.key
  type     = each.value.options.type
  size     = each.value.size
  image    = each.value.source_type == "image" ? each.value.source : null
  snapshot = each.value.source_type == "snapshot" ? each.value.source : null
  labels   = merge(var.labels, {
    disk_name  = each.value.name
    disk_type  = each.value.options.type
    created_by = "iac_tool_ran_by_ccoe_team"
  })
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
  snapshot      = each.value.source_type == "snapshot" ? each.value.source : null
  labels        = merge(var.labels, {
    disk_name = each.value.name
    disk_type = each.value.options.type
  })
}
