# Terraform Subnet Module

This submodule is part of the the `network` module. It creates the individual vpc subnets.

It supports creating:

- Subnets within vpc network.

## Usage

Basic usage of this submodule is as follows:

```hcl
module "vpc" {
    source  = "../../../subnet"
    version = "~> 2.0.0"

    project_id   = "<PROJECT ID>"
    network_name = "ccoe-example-vpc"

    subnet = [
        {
            subnet_name           = "ccoe-subnet-01"
            subnet_ip             = "10.10.10.0/24"
            subnet_region         = "us-west1"
        },
        {
            subnet_name           = "ccoe-subnet-02"
            subnet_ip             = "10.10.20.0/24"
            subnet_region         = "us-west1"
            subnet_private_access = "true"
            subnet_flow_logs      = "true"
            description           = "This subnet has a description"
            purpose               = "INTERNAL_HTTPS_LOAD_BALANCER"
            role                  = "ACTIVE"
        },
        {
            subnet_name                  = "ccoe-subnet-03"
            subnet_ip                    = "10.10.30.0/24"
            subnet_region                = "us-west1"
            subnet_flow_logs             = "true"
            subnet_flow_logs_interval    = "INTERVAL_10_MIN"
            subnet_flow_logs_sampling    = 0.7
            subnet_flow_logs_metadata    = "INCLUDE_ALL_METADATA"
            subnet_flow_logs_filter_expr = "true"
        }
    ]

    secondary_ranges = {
        ccoe-subnet-01 = [
            {
                range_name    = "ccoe-subnet-01-secondary-01"
                ip_cidr_range = "192.168.64.0/24"
            },
        ]

        ccoe-subnet-02 = []
    }
}
```

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| vpc\_name | The name of the VPC where subnet will be created | `string` | n/a | yes |
| project\_id | The ID of the project where subnet will be created | `string` | n/a | yes |
| secondary\_ip\_ranges | Secondary IP ranges that will be used in some of the subnet | `map(list(object({ range_name = string, ip_cidr_range = string })))` | `{}` | no |
| subnet | The list of subnets being created | `list(map(string))` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| subnetwork_self_links | The created subnet resources |
