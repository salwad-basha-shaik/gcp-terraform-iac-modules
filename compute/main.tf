module "virtual_machine" {
  # for_each           = { for vm in var.vm : "gcp${vm.platform}${vm.os_type}${vm.application}${vm.environment}" => vm }
  for_each           = { for vm in var.vm : "gcp${vm.platform}${vm.os_type}${vm.application}${vm.environment}" => vm... }
  source             = "./vm"
  project_id         = var.project_id
  region             = var.region
  zone               = var.zone
  instance_type      = each.value.instance_type
  instance_count     = each.value.instance_count
  platform           = each.value.platform
  os_type            = each.value.os_type
  application        = each.value.application
  environment        = each.value.environment
  network_interfaces = each.value.network_interfaces
  attached_disks     = each.value.attached_disks
  boot_disk          = each.value.boot_disk
  mandatory_tags     = each.value.mandatory_tags
  tags               = each.value.tags
}
