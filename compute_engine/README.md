<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 0.13 |
| <a name="requirement_google"></a> [google](#requirement\_google) | >= 4.42, < 5.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | >= 4.42, < 5.0 |

## Examples
```hcl

for basic compute engine instance:

locals {
  project_vars     = read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}
terraform {
   source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//compute_engine?ref=main"
}
include {
  path = find_in_parent_folders()
}
inputs = {
  platform        = "helix"
  environment     = "dev"
  project_id      = local.project
  instance_name   = "helix-web-server"
  instance_count  = 1
  machine_type    = "e2-medium"
  zone            = "us-central1-a"
  region          = "us-central1"
  subnetwork      = "default"
  labels = {
    owner                 = "test"
    costcenter            = "607"
    department            = "ccoe"
    projectname           = local.project
    projectcode           = local.project
    application-role      = "app"
    cloud-service-name    = "gcp"
    application = "helix"
    data-classification   = "internal"
    data-owner            = "test"
    deployment-date       = "20-7-23"
    software-version      = "not_applicable"
  }
  }
```

```hcl

for compute engine with external ip and firewall rules:

locals {
  project_vars     = read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}
terraform {
   source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//compute_engine?ref=main"
}
include {
  path = find_in_parent_folders()
}
inputs = {
  platform        = "helix"
  environment     = "prod"
  project_id      = local.project
  instance_name   = "helix-app-server"
  instance_count  = 2
  machine_type    = "e2-standard-2"
  zone            = "us-central1-a"
  region          = "us-central1"
  subnetwork      = "helix-subnet"
  external_ip     = true
  boot_disk_image = "debian-cloud/debian-11"
  boot_disk_size_gb = 50
  boot_disk_type = "pd-ssd"
  network_tags = ["helix-app", "web-server"]
  metadata = {
    enable-oslogin = "TRUE"
    shutdown-script = "sudo shutdown -h now"
  }
  startup_script = <<-EOF
    #!/bin/bash
    apt-get update
    apt-get install -y nginx
    systemctl enable nginx
    systemctl start nginx
  EOF
  service_account_email = "helix-sa@${local.project}.iam.gserviceaccount.com"
  firewall_rules = [
    {
      name          = "allow-http"
      network       = "default"
      protocol      = "tcp"
      ports         = ["80", "443"]
      source_ranges = ["0.0.0.0/0"]
    },
    {
      name          = "allow-ssh"
      network       = "default"
      protocol      = "tcp"
      ports         = ["22"]
      source_ranges = ["10.0.0.0/8"]
    }
  ]
  labels = {
    owner                 = "test"
    costcenter            = "607"
    department            = "ccoe"
    projectname           = local.project
    projectcode           = local.project
    application-role      = "app"
    cloud-service-name    = "gcp"
    application = "helix"
    data-classification   = "internal"
    data-owner            = "test"
    deployment-date       = "20-7-23"
    software-version      = "not_applicable"
  }
  }
```

```hcl

for preemptible instance for batch processing:

locals {
  project_vars     = read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}
terraform {
   source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//compute_engine?ref=main"
}
include {
  path = find_in_parent_folders()
}
inputs = {
  platform        = "helix"
  environment     = "dev"
  project_id      = local.project
  instance_name   = "helix-batch-processor"
  instance_count  = 3
  machine_type    = "e2-standard-4"
  zone            = "us-central1-a"
  region          = "us-central1"
  subnetwork      = "helix-subnet"
  external_ip     = false
  preemptible = true
  automatic_restart = false
  on_host_maintenance = "TERMINATE"
  labels = {
    owner                 = "test"
    costcenter            = "607"
    department            = "ccoe"
    projectname           = local.project
    projectcode           = local.project
    application-role      = "app"
    cloud-service-name    = "gcp"
    application = "helix"
    data-classification   = "internal"
    data-owner            = "test"
    deployment-date       = "20-7-23"
    software-version      = "not_applicable"
  }
  }
```

## Resources

| Name | Type |
|------|------|
| [google_compute_instance.vm_instance](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_instance) | resource |
| [google_compute_address.external_ip](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_address) | resource |
| [google_compute_firewall.firewall_rules](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_firewall) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_platform"></a> [platform](#input\_platform) | Name of the platform to which the compute instance belongs. | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment for the compute instance (e.g., dev, sit, uat, prod). | `string` | n/a | yes |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | GCP Project ID where the compute instance will be created. | `string` | n/a | yes |
| <a name="input_instance_name"></a> [instance\_name](#input\_instance\_name) | Base name for the compute instance(s). | `string` | n/a | yes |
| <a name="input_zone"></a> [zone](#input\_zone) | Zone where the compute instance will be created. | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | Region for external IP addresses and other regional resources. | `string` | n/a | yes |
| <a name="input_subnetwork"></a> [subnetwork](#input\_subnetwork) | Subnetwork to attach the compute instance to. | `string` | n/a | yes |
| <a name="input_labels"></a> [labels](#input\_labels) | Label Key, Value pairs for the compute instance. Must include all mandatory labels. | `map(string)` | `{}` | yes |
| <a name="input_instance_count"></a> [instance\_count](#input\_instance\_count) | Number of instances to create. | `number` | `1` | no |
| <a name="input_machine_type"></a> [machine\_type](#input\_machine\_type) | Machine type for the compute instance. | `string` | `"e2-medium"` | no |
| <a name="input_boot_disk_image"></a> [boot\_disk\_image](#input\_boot\_disk\_image) | Boot disk image for the compute instance. | `string` | `"debian-cloud/debian-11"` | no |
| <a name="input_boot_disk_size_gb"></a> [boot\_disk\_size\_gb](#input\_boot\_disk\_size\_gb) | Size of the boot disk in GB. | `number` | `20` | no |
| <a name="input_boot_disk_type"></a> [boot\_disk\_type](#input\_boot\_disk\_type) | Type of the boot disk. | `string` | `"pd-standard"` | no |
| <a name="input_auto_delete_boot_disk"></a> [auto\_delete\_boot\_disk](#input\_auto\_delete\_boot\_disk) | Whether to auto-delete the boot disk when the instance is deleted. | `bool` | `true` | no |
| <a name="input_attached_disks"></a> [attached\_disks](#input\_attached\_disks) | List of attached disks configuration. | <pre>list(object({<br>    source      = string<br>    device_name = string<br>    mode        = string<br>  }))</pre> | `[]` | no |
| <a name="input_subnetwork_project"></a> [subnetwork\_project](#input\_subnetwork\_project) | Project ID of the subnetwork. | `string` | `null` | no |
| <a name="input_network_ip"></a> [network\_ip](#input\_network\_ip) | Private IP address to assign to the instance. | `string` | `null` | no |
| <a name="input_external_ip"></a> [external\_ip](#input\_external\_ip) | Whether to assign an external IP address. | `bool` | `false` | no |
| <a name="input_network_tags"></a> [network\_tags](#input\_network\_tags) | Network tags to apply to the compute instance. | `list(string)` | `[]` | no |
| <a name="input_metadata"></a> [metadata](#input\_metadata) | Metadata key/value pairs to make available from within the instance. | `map(string)` | `{}` | no |
| <a name="input_ssh_keys"></a> [ssh\_keys](#input\_ssh\_keys) | SSH keys to add to the instance metadata. | `string` | `""` | no |
| <a name="input_startup_script"></a> [startup\_script](#input\_startup\_script) | Script to run on startup. | `string` | `""` | no |
| <a name="input_service_account_email"></a> [service\_account\_email](#input\_service\_account\_email) | Service account email to attach to the instance. | `string` | `""` | no |
| <a name="input_service_account_scopes"></a> [service\_account\_scopes](#input\_service\_account\_scopes) | List of scopes for the service account. | `list(string)` | `["https://www.googleapis.com/auth/cloud-platform"]` | no |
| <a name="input_automatic_restart"></a> [automatic\_restart](#input\_automatic\_restart) | Specifies if the instance should be automatically restarted if it was terminated by Compute Engine. | `bool` | `true` | no |
| <a name="input_on_host_maintenance"></a> [on\_host\_maintenance](#input\_on\_host\_maintenance) | Describes maintenance behavior for the instance. | `string` | `"MIGRATE"` | no |
| <a name="input_preemptible"></a> [preemptible](#input\_preemptible) | Specifies if the instance is preemptible. | `bool` | `false` | no |
| <a name="input_prevent_destroy"></a> [prevent\_destroy](#input\_prevent\_destroy) | Whether to prevent destruction of the compute instance. | `bool` | `false` | no |
| <a name="input_firewall_rules"></a> [firewall\_rules](#input\_firewall\_rules) | List of firewall rules to create. | <pre>list(object({<br>    name           = string<br>    network        = string<br>    protocol       = string<br>    ports          = list(string)<br>    source_ranges  = list(string)<br>  }))</pre> | `[]` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_instance_names"></a> [instance\_names](#output\_instance\_names) | Names of the created compute instances. |
| <a name="output_instance_ids"></a> [instance\_ids](#output\_instance\_ids) | IDs of the created compute instances. |
| <a name="output_instance_self_links"></a> [instance\_self\_links](#output\_instance\_self\_links) | Self-links of the created compute instances. |
| <a name="output_internal_ips"></a> [internal\_ips](#output\_internal\_ips) | Internal IP addresses of the created compute instances. |
| <a name="output_external_ips"></a> [external\_ips](#output\_external\_ips) | External IP addresses of the created compute instances (if enabled). |
| <a name="output_cpu_platform"></a> [cpu\_platform](#output\_cpu\_platform) | CPU platform of the created compute instances. |
| <a name="output_machine_type"></a> [machine\_type](#output\_machine\_type) | Machine type of the created compute instances. |
| <a name="output_zone"></a> [zone](#output\_zone) | Zone where the compute instances are located. |
| <a name="output_status"></a> [status](#output\_status) | Status of the created compute instances. |
| <a name="output_labels"></a> [labels](#output\_labels) | Labels applied to the compute instances. |
<!-- END_TF_DOCS -->