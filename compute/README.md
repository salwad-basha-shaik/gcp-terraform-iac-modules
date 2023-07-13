<!-- BEGIN_TF_DOCS -->
## Requirements

This module creates a Google Compute Engine instance with configurable options.


| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 0.13 |
| <a name="requirement_google"></a> [google](#requirement\_google) | >= 4.42, < 5.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | >= 4.42, < 5.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [google_compute_disk.disks](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_disk) | resource |
| [google_compute_instance.vm](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_instance) | resource |
| [google_compute_region_disk.disks](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_region_disk) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_attached_disk_defaults"></a> [attached\_disk\_defaults](#input\_attached\_disk\_defaults) | Defaults for attached disks options. | <pre>object({<br>    mode         = string<br>    replica_zone = string<br>    type         = string<br>  })</pre> | <pre>{<br>  "auto_delete": true,<br>  "mode": "READ_WRITE",<br>  "replica_zone": null,<br>  "type": "pd-balanced"<br>}</pre> | no |
| <a name="input_attached_disks"></a> [attached\_disks](#input\_attached\_disks) | Additional disks, if options is null defaults will be used in its place. Source type is one of 'image' (zonal disks in vms and template), 'snapshot' (vm), 'existing', and null. | <pre>list(object({<br>    name        = string<br>    size        = string<br>    source      = string<br>    source_type = string<br>    options = object({<br>      mode         = string<br>      replica_zone = string<br>      type         = string<br>    })<br>  }))</pre> | `[]` | no |
| <a name="input_boot_disk"></a> [boot\_disk](#input\_boot\_disk) | Boot disk properties. | <pre>object({<br>    image = string<br>    size  = number<br>    type  = string<br>  })</pre> | <pre>{<br>  "image": "projects/ubuntu-os-cloud/global/images/family/ubuntu-2004-lts",<br>  "size": 10,<br>  "type": "pd-balanced"<br>}</pre> | no |
| <a name="input_boot_disk_delete"></a> [boot\_disk\_delete](#input\_boot\_disk\_delete) | Auto delete boot disk. | `bool` | `true` | no |
| <a name="input_can_ip_forward"></a> [can\_ip\_forward](#input\_can\_ip\_forward) | Enable IP forwarding. | `bool` | `false` | no |
| <a name="input_confidential_compute"></a> [confidential\_compute](#input\_confidential\_compute) | Enable Confidential Compute for these instances. | `bool` | `false` | no |
| <a name="input_description"></a> [description](#input\_description) | Description of a Compute Instance. | `string` | `"Managed by the compute-vm Terraform module."` | no |
| <a name="input_enable_display"></a> [enable\_display](#input\_enable\_display) | Enable virtual display on the instances. | `bool` | `false` | no |
| <a name="input_encryption"></a> [encryption](#input\_encryption) | Encryption options. Only one of kms\_key\_self\_link and disk\_encryption\_key\_raw may be set. If needed, you can specify to encrypt or not the boot disk. | <pre>object({<br>    disk_encryption_key_raw = string<br>    kms_key_self_link       = string<br>  })</pre> | `null` | no |
| <a name="input_firewall_rules"></a> [firewall\_rules](#input\_firewall\_rules) | Firewall rules to be added to vnet | <pre>object({<br>    source_ranges = list(string)<br>    target_tags   = list(string)<br>    protocol      = string<br>    ports         = list(string)<br>  })</pre> | <pre>{<br>  "ports": [<br>    "22",<br>    "6443",<br>    "2379-2380",<br>    "10250-10252",<br>    "10257",<br>    "10259",<br>    "30000-32767",<br>    "8080",<br>    "443",<br>    "80"<br>  ],<br>  "protocol": "tcp",<br>  "source_ranges": [<br>    "0.0.0.0/0"<br>  ],<br>  "target_tags": []<br>}</pre> | no |
| <a name="input_hostname"></a> [hostname](#input\_hostname) | Instance FQDN name. | `string` | `null` | no |
| <a name="input_instance_type"></a> [instance\_type](#input\_instance\_type) | Instance type. | `string` | `"e2-standard-2"` | no |
| <a name="input_labels"></a> [labels](#input\_labels) | Instance labels. | `map(string)` | `{}` | no |
| <a name="input_min_cpu_platform"></a> [min\_cpu\_platform](#input\_min\_cpu\_platform) | Minimum CPU platform. | `string` | `null` | no |
| <a name="input_name"></a> [name](#input\_name) | Instance name. | `string` | n/a | yes |
| <a name="input_network_interface_options"></a> [network\_interface\_options](#input\_network\_interface\_options) | Network interfaces extended options. The key is the index of the inteface to configure. The value is an object with alias\_ips and nic\_type. Set alias\_ips or nic\_type to null if you need only one of them. | <pre>map(object({<br>    alias_ips = map(string)<br>    nic_type  = string<br>  }))</pre> | `{}` | no |
| <a name="input_network_interfaces"></a> [network\_interfaces](#input\_network\_interfaces) | Network interfaces configuration. Use self links for Shared VPC, set addresses to null if not needed. | <pre>list(object({<br>    nat        = bool<br>    network    = string<br>    subnetwork = string<br>    addresses = object({<br>      internal = string<br>      external = string<br>    })<br>  }))</pre> | n/a | yes |
| <a name="input_options"></a> [options](#input\_options) | Instance options. | <pre>object({<br>    allow_stopping_for_update = bool<br>    deletion_protection       = bool<br>    preemptible               = bool<br>  })</pre> | <pre>{<br>  "allow_stopping_for_update": true,<br>  "deletion_protection": false,<br>  "preemptible": false<br>}</pre> | no |
| <a name="input_privatekey"></a> [privatekey](#input\_privatekey) | privatekey | `string` | `"docker_rsa"` | no |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | Project id. | `string` | n/a | yes |
| <a name="input_publickey"></a> [publickey](#input\_publickey) | publickey | `string` | `"docker_rsa.pub"` | no |
| <a name="input_publickey_dir"></a> [publickey\_dir](#input\_publickey\_dir) | publickey directory | `string` | `"../keys/docker_rsa.pub"` | no |
| <a name="input_region"></a> [region](#input\_region) | Compute region. | `string` | n/a | yes |
| <a name="input_scratch_disks"></a> [scratch\_disks](#input\_scratch\_disks) | Scratch disks configuration. | <pre>object({<br>    count     = number<br>    interface = string<br>  })</pre> | <pre>{<br>  "count": 0,<br>  "interface": "NVME"<br>}</pre> | no |
| <a name="input_service_account_email"></a> [service\_account\_email](#input\_service\_account\_email) | Service account email. Unused if service account is auto-created. | `string` | `null` | no |
| <a name="input_service_account_scopes"></a> [service\_account\_scopes](#input\_service\_account\_scopes) | Scopes applied to service account. | `list(string)` | <pre>[<br>  "userinfo-email",<br>  "compute-ro",<br>  "storage-ro"<br>]</pre> | no |
| <a name="input_shielded_config"></a> [shielded\_config](#input\_shielded\_config) | Shielded VM configuration of the instances. | <pre>object({<br>    enable_secure_boot          = bool<br>    enable_vtpm                 = bool<br>    enable_integrity_monitoring = bool<br>  })</pre> | `null` | no |
| <a name="input_tag_bindings"></a> [tag\_bindings](#input\_tag\_bindings) | Tag bindings for this instance, in key => tag value id format. | `map(string)` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Instance network tags for firewall rule targets. | `list(string)` | <pre>[<br>  "http-server",<br>  "https-server"<br>]</pre> | no |
| <a name="input_user"></a> [user](#input\_user) | user for ssh | `string` | `"docker"` | no |
| <a name="input_zone"></a> [zone](#input\_zone) | Compute zone. | `string` | n/a | yes |

## Outputs

No outputs.