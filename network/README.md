# Terraform VPC Module

This module is part of the the `network` module. It creates a vpc network and optionally enables it as a Shared VPC host project.

It supports creating:

- A VPC Network
- A Subnet
- Optionally enabling the network as a Shared VPC host
- Route
- Internal_ip
- Firewall

## Usage

Basic usage of this submodule is as follows:

```hcl
inputs = {
    zone       = "us-east1-b"

    vpcs = [
    "vpc1",
    "vpc2",
    ]
    vpcs = [
        {
        name = "vpc1"
        shared = false
        },
        {
        name = "vpc2"
        shared = true
        }
    ]
    subnets = [
    {
        vpc_name    = "vpc1"
        subnet_name = "subnet1"
        cidr_block  = "10.1.1.0/24"
        secondary_ip_ranges = [
        {
            range_name    = "subnet1-secondary-range1"
            ip_cidr_range = "10.1.10.0/24"
        },
        {
            range_name    = "subnet1-secondary-range2"
            ip_cidr_range = "10.1.11.0/24"
        }
        ]
    },
    {
        vpc_name    = "vpc2"
        subnet_name = "subnet2-1"
        cidr_block  = "10.2.1.0/24"
        secondary_ip_ranges = [
        {
            range_name    = "subnet2-1-secondary-range1"
            ip_cidr_range = "10.2.10.0/24"
        }
        ]
    },
    ]


    routes = [
    {
        vpc_name          = "vpc1"
        description       = "route1"
        route_name        = "route1"
        dest_range        = "0.0.0.0/0"
        priority          = 1001
        next_hop_ip       = "10.1.1.11"
        next_hop_instance = ""
        next_hop_gateway  = false
    },
    {
        vpc_name          = "vpc2"
        description       = "route2"
        route_name        = "route2"
        dest_range        = "10.1.1.0/24"
        priority          = 1000
        next_hop_ip       = "10.2.1.16"
        next_hop_instance = ""
        next_hop_gateway  = false
    },
    ]

    internal_ips = [
    {
        vpc_name    = "vpc1"
        subnet_name = "subnet1"
        ip_name     = "ip1"
        ip_address  = "10.1.1.10"
    },
    {
        vpc_name    = "vpc2"
        subnet_name = "subnet2-1"
        ip_name     = "ip2"
        ip_address  = "10.2.1.10"
    },
    ]

    firewall_rules = [
    {
        vpc_name      = "vpc1"
        firewall_name = "fw1"
        direction     = "INGRESS"
        source_ranges = ["0.0.0.0/0"]
        target_tags   = ["web"]
        allow = {
        protocol = "tcp"
        ports    = ["80", "443"]
        }
    },
    {
        vpc_name      = "vpc2"
        firewall_name = "fw2"
        direction     = "EGRESS"
        source_ranges = ["10.2.1.0/24"]
        target_tags   = []
        allow = {
        protocol = "tcp"
        ports    = ["22"]
        }
    },
    ]
}
```

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
# Project README

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| location | The location of the resources | string | us-central1 |
| region | The region where the resources are located | string | us-west1 |
| vpcs | List of VPC names | list(string) | ["vpc1", "vpc2"] |
| subnets | List of subnet names | list(string) | ["subnet1", "subnet2"] |
| routes | List of route names | list(string) | ["route1", "route2"] |
| internal_ips | List of internal IP addresses | list(string) | ["10.0.0.1", "10.0.0.2"] |
| firewall_rules | List of firewall rule names | list(string) | ["fw-rule1", "fw-rule2"] |

## Outputs

| Name | Description |
|------|-------------|
| network_self_links | List of network self-links |
| subnetwork_self_links | List of subnetwork self-links |
| route_names | List of route names |
| internal_ip_addresses | List of internal IP addresses |
| firewall_rule_names | List of firewall rule names |


<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->