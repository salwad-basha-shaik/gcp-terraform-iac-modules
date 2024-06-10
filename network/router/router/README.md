<!-- BEGIN_TF_DOCS -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | n/a |

## Example

```hcl
locals {
  project_vars = can(file("${get_terragrunt_dir()}/project.hcl")) ? read_terragrunt_config("project.hcl") : read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//network/router/router?ref=main"
}

include {
  path = find_in_parent_folders()
}

inputs = {
   name   = "test-router1"
   region = "us-west1"
   bgp = {
     asn = "65001"
     advertised_groups = ["ALL_SUBNETS"]
   }
   project = local.project
   network = "projects/analytics-poc-admin/global/networks/ccoe-vpc-test2"
}


```

## Resources

| Name | Type |
|------|------|
| [google_compute_router.router](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_router) | resource |
| [google_compute_router_nat.nats](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_router_nat) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_bgp"></a> [bgp](#input\_bgp) | BGP information specific to this router. | <pre>object({<br>    asn               = string<br>    advertise_mode    = optional(string, "CUSTOM")<br>    advertised_groups = optional(list(string))<br>    advertised_ip_ranges = optional(list(object({<br>      range       = string<br>      description = optional(string)<br>    })), [])<br>    keepalive_interval = optional(number)<br>  })</pre> | `null` | no |
| <a name="input_description"></a> [description](#input\_description) | An optional description of this resource | `string` | `null` | no |
| <a name="input_name"></a> [name](#input\_name) | Name of the router | `string` | n/a | yes |
| <a name="input_nats"></a> [nats](#input\_nats) | NATs to deploy on this router. | <pre>list(object({<br>    name                                = string<br>    nat_ip_allocate_option              = optional(string)<br>    source_subnetwork_ip_ranges_to_nat  = optional(string)<br>    nat_ips                             = optional(list(string), [])<br>    min_ports_per_vm                    = optional(number)<br>    max_ports_per_vm                    = optional(number)<br>    udp_idle_timeout_sec                = optional(number)<br>    icmp_idle_timeout_sec               = optional(number)<br>    tcp_established_idle_timeout_sec    = optional(number)<br>    tcp_transitory_idle_timeout_sec     = optional(number)<br>    tcp_time_wait_timeout_sec           = optional(number)<br>    enable_endpoint_independent_mapping = optional(bool)<br>    enable_dynamic_port_allocation      = optional(bool)<br><br>    log_config = optional(object({<br>      enable = optional(bool, true)<br>      filter = optional(string, "ALL")<br>    }), {})<br><br>    subnetworks = optional(list(object({<br>      name                     = string<br>      source_ip_ranges_to_nat  = list(string)<br>      secondary_ip_range_names = optional(list(string))<br>    })), [])<br><br>  }))</pre> | `[]` | no |
| <a name="input_network"></a> [network](#input\_network) | A reference to the network to which this router belongs | `string` | n/a | yes |
| <a name="input_project"></a> [project](#input\_project) | The project ID to deploy to | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | Region where the router resides | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_nat"></a> [nat](#output\_nat) | Created NATs |
| <a name="output_router"></a> [router](#output\_router) | Created Router |
<!-- END_TF_DOCS -->
