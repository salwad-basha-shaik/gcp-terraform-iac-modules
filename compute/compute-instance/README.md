# Project Configuration

This repository contains the Terraform configuration to deploy a virtual machine on Google Cloud Platform.

## Variables

The following variables can be configured in the `variables.tf` file:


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
