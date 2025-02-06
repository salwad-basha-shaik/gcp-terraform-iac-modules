# Project Configuration

This repository contains the Terraform configuration to deploy a virtual machine on Google Cloud Platform.

## Variables

The following variables can be configured in the `variables.tf` file:

## Examples
```hcl
locals {
  project_vars     = read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//compute/compute-instance?ref=main"
}

include {
  path = "${find_in_parent_folders()}"
}


inputs = {
project_id = local.project
region     = "us-west1"
zone       = "us-west1-a"

vm = [
  {
    instance_type = "n2-custom-16-131072-ext"
    platform = "helix"
    os_type = "wn"
    application = "intrcon"
    environment = "d"
    user          = "vk"
    network_interfaces = [
      {
        network    = "projects/nonprod-shared-l2/global/networks/eqx-nonprod" # virtual network name or self_link
        subnetwork = "projects/nonprod-shared-l2/regions/us-west1/subnetworks/eqx-helix-ds-shared-dev"
        nat        = false
        addresses  = null # have two keys internal and external. internal = private_ip address external = public_ip address eg. mentioned below. If set to null they will be auto assigned. external_ip is only assigned if nat is true.
      }
    ]

   attached_disks = [
  {
    name         = "disk-7"
    mode         = "READ_WRITE"
    source       = null 
    size         = 1000
    source_type  = null
    options = {
      type = "pd-ssd"
      mode = "READ_WRITE"
      replica_zone = null  
    }
  }
]
    
    

    boot_disk = {
      image = "projects/gcp-admin-proj/global/images/equinix-windows-19"
      type  = "pd-ssd" #pd-standard, pd-balanced or pd-ssd
      size  = 100
    }
    labels = {
      costcenter   = "607"
      department   = "it-analytics"
      projectname  = local.project
      projectcode  = local.project
      environment  = "dev"
      application  = "intrcon-rcmd"
      application-role = ""
      cloud-service-name = "gcp"
      data-classification = "none"
      data-owner  = ""
      deployment-date ="02-06-25"
      software-version =""
      owner = "gcp-hlx-itds-intrcon-rcmd-datascientists-leads"
      management = "equnix_managed"
    }  
  }
]
}
```

## Inputs

The following table lists the inputs that can be configured in the `variables.tf` file:

| Name                | Description                              | Type              | Default | Required |
|---------------------|------------------------------------------|-------------------|---------|:--------:|
| `project_id`        | The ID of the Google Cloud project        | `string`          |         |    Yes   |
| `region`            | The region where the resources will be deployed | `string`     |         |    Yes   |
| `zone`              | The zone where the resources will be deployed   | `string`     |         |    Yes   |
| `vm`                | The virtual machines                      | `list(object({   |         |    Yes   |
|                     |                                          |   `instance_count` = `number` |  |          |
|                     |                                          |   `platform` = `string` |        |          |
|                     |                                          |   `os_type` = `string` |           |          |
|                     |                                          |   `application` = `string` |        |          |
|                     |                                          |   `environment` = `string` |        |          |
|                     |                                          |   `instance_type` = `string` |      |          |
|                     |                                          |   `tags` = `any` |                  |          |
|                     |                                          |   `mandatory_tags` = `object({` |  |          |
|                     |                                          |     `application` = `string` |     |          |
|                     |                                          |     `owner` = `string` |            |          |
|                     |                                          |     `environment` = `string` |     |          |
|                     |                                          |   `})` |                            |          |
|                     |                                          |   `network_interfaces` = `list(object({` | |       |
|                     |                                          |     `nat` = `bool` |               |          |
|                     |                                          |     `network` = `string` |          |          |
|                     |                                          |     `subnetwork` = `string` |       |          |
|                     |                                          |     `addresses` = `object({` |       |          |
|                     |                                          |       `internal` = `string` |        |          |
|                     |                                          |       `external` = `string` |        |          |
|                     |                                          |     `})` |                            |          |
|                     |                                          |   `}))` |                           |          |



## Usage

1. Set the values for the variables in the `variables.tf` file according to your requirements.

2. Initialize the Terraform configuration by running the following command:

   ```bash
   terraform init
