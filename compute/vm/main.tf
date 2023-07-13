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
  })
  # dynamic "disk_encryption_key" {
  #   for_each = var.encryption != null ? [""] : []
  #   content {
  #     raw_key           = var.encryption.disk_encryption_key_raw
  #     kms_key_self_link = var.encryption.kms_key_self_link
  #   }
  # }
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
  #image         = each.value.source_type == "image" ? each.value.source : null
  snapshot = each.value.source_type == "snapshot" ? each.value.source : null
  labels = merge(var.labels, {
    disk_name = each.value.name
    disk_type = each.value.options.type
  })
  # dynamic "disk_encryption_key" {
  #   for_each = var.encryption != null ? [""] : []
  #   content {
  #     raw_key = var.encryption.disk_encryption_key_raw
  #     #kms_key_name = var.encryption.kms_key_self_link
  #   }
  # }
}



resource "google_compute_instance" "vm" {
  count                     = var.instance_count
  project                   = var.project_id
  zone                      = var.zone
  name                      = "gcp${var.platform}${var.os_type}${var.application}${var.environment}0${count.index+1}"
  hostname                  = var.hostname
  description               = var.description
  # tags                      = var.tags
  machine_type              = var.instance_type
  min_cpu_platform          = var.min_cpu_platform
  can_ip_forward            = var.can_ip_forward
  allow_stopping_for_update = var.options.allow_stopping_for_update
  deletion_protection       = var.options.deletion_protection
  enable_display            = var.enable_display
  labels                    = merge(var.mandatory_tags, var.tags)

  # dynamic "attached_disk" {
  #   for_each = local.attached_disks
  #   iterator = config
  #   content {
  #     device_name = config.value.name
  #     mode        = config.value.options.mode
  #     source      = config.value.source
  #   }
  # }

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
    #disk_encryption_key_raw = var.encryption != null ? var.encryption.disk_encryption_key_raw : null
    #kms_key_self_link       = var.encryption != null ? var.encryption.kms_key_self_link : null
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
      network_ip = try(config.value.addresses.internal, null)
      dynamic "access_config" {
        for_each = config.value.nat ? [""] : []
        content {
          nat_ip = try(config.value.addresses.external, null)
        }
      }
      # dynamic "alias_ip_range" {
      #   for_each = local.network_interface_options[config.key].alias_ips != null ? local.network_interface_options[config.key].alias_ips : {}
      #   iterator = config_alias
      #   content {
      #     subnetwork_range_name = config_alias.key
      #     ip_cidr_range         = config_alias.value
      #   }
      # }
      #nic_type = local.network_interface_options[config.key].nic_type
    }
  }

  service_account {
    email  = var.service_account_email
    scopes = var.service_account_scopes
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

  # metadata = {
  #   ssh-keys = "${var.user}:${file("${var.publickey}")} \nroot:${file("${var.publickey}")}"
  # }

  # metadata = {
  #   ssh-keys = "${var.user}:${file("${var.publickey}")}"
  # }

}
