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
  resource_tags                   = var.resource_tags
  labels                    = merge(var.labels, {
    management = "equnix_managed"
    created_by = "ccoe-iac"
  })


  dynamic "attached_disk" {
    for_each = var.attached_disks
    iterator = config
    content {
      device_name = config.value.name
      mode        = config.value.options.mode
      source      = try(google_compute_region_disk.disks[config.value.name].self_link, google_compute_disk.disks[config.value.name].name)
    }
  }

  boot_disk {
    auto_delete = var.boot_disk_delete
    initialize_params {
      type  = var.boot_disk.type
      image = var.boot_disk.image
      size  = var.boot_disk.size
    }
  }

  dynamic "confidential_instance_config" {
    for_each = var.confidential_compute ? [""] : []
    content {
      enable_confidential_compute = true
    }
  }

  dynamic "network_interface" {
    for_each = var.network_interfaces
    iterator = config
    content {
      network    = config.value.network
      subnetwork = config.value.subnetwork
      #network_ip = try(config.value.addresses.internal, null)
      network_ip = null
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
    #scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }

  metadata = {
    "enable-oslogin" = "true"
    "enable-osconfig" = "true"

  }


  dynamic "shielded_instance_config" {
    for_each = var.shielded_config != null ? [var.shielded_config] : []
    iterator = config
    content {
      enable_secure_boot          = config.value.enable_secure_boot
      enable_vtpm                 = config.value.enable_vtpm
      enable_integrity_monitoring = config.value.enable_integrity_monitoring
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
  labels = merge(var.labels, {
    disk_name = each.value.name
    disk_type = each.value.options.type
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
  snapshot = each.value.source_type == "snapshot" ? each.value.source : null
  labels = merge(var.labels, {
    disk_name = each.value.name
    disk_type = each.value.options.type
  })
}
