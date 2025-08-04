locals {
  attached_disks = {
    for disk in var.attached_disks :
    disk.name => merge(disk, {
      options = disk.options == null ? var.attached_disk_defaults : disk.options
    })
  }

  attached_disks_regional = {
    for k, v in local.attached_disks :
    k => v if try(v.options.replica_zone, null) != null
  }
  attached_disks_zonal = {
    for k, v in local.attached_disks :
    k => v if try(v.options.replica_zone, null) == null
  }
  on_host_maintenance = (
    var.options.preemptible || var.confidential_compute
    ? "TERMINATE"
    : "MIGRATE"
  )
 # region = join("-", slice(split("-", var.zone), 0, 2))

  network_interface_options = {
    for i, v in var.network_interfaces : i => lookup(var.network_interface_options, i, {
      alias_ips = null,
      nic_type  = null
    })
  }
  #external_ip = google_compute_instance.vm.network_interface.0.access_config.0.nat_ip
}
