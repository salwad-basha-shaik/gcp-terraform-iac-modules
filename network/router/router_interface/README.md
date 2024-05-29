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
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//network/router/router_interface?ref=main"
}

include {
  path = find_in_parent_folders()
}

inputs = {
  interface_name = "int-1"
  project = "analytics-poc-admin"
  router = "test-router1"
  region = "us-west1"
  vpn_tunnel = "vpn-gateway" 
  ip_range = "169.254.1.2"
  peers = [{
    peer_name       = "example-peer"
    peer_ip_address = "169.254.1.2"
    peer_asn        = 65001
  }]
}

```

## Resources

| Name | Type |
|------|------|
| [google_compute_router_interface.interface](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_router_interface) | resource |
| [google_compute_router_peer.peers](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_router_peer) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_interconnect_attachment"></a> [interconnect\_attachment](#input\_interconnect\_attachment) | The name or resource link to the VLAN interconnect for this interface | `string` | `null` | no |
| <a name="input_interface_name"></a> [interface\_name](#input\_interface\_name) | The name of the interface | `string` | n/a | yes |
| <a name="input_ip_range"></a> [ip\_range](#input\_ip\_range) | IP address and range of the interface | `string` | `null` | no |
| <a name="input_peers"></a> [peers](#input\_peers) | BGP peers for this interface. | <pre>list(object({<br>    peer_name                      = string<br>    peer_ip_address           = string<br>    peer_asn                  = string<br>    advertised_route_priority = optional(number)<br>    bfd = object({<br>      session_initialization_mode = string<br>      min_transmit_interval       = optional(number)<br>      min_receive_interval        = optional(number)<br>      multiplier                  = optional(number)<br>    })<br>  }))</pre> | `[]` | no |
| <a name="input_project"></a> [project](#input\_project) | The project ID to deploy to | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | Region where the interface resides | `string` | n/a | yes |
| <a name="input_router"></a> [router](#input\_router) | Name of the router the interface resides | `string` | n/a | yes |
| <a name="input_vpn_tunnel"></a> [vpn\_tunnel](#input\_vpn\_tunnel) | The name or resource link to the VPN tunnel this interface will be linked to | `string` | `null` | no |

## Outputs

No outputs.
<!-- END_TF_DOCS -->
