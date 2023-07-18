# Project Configuration

This repository contains the Terraform configuration to deploy a virtual machine on Google Cloud Platform.

## Variables

The following variables can be configured in the `variables.tf` file:

### project_id

- Description: The ID of the Google Cloud project.
- Type: String

### region

- Description: The region where the resources will be deployed.
- Type: String

### zone

- Description: The zone where the resources will be deployed.
- Type: String

### vm

- Description: The virtual machines.
- Type: List(Object)

  - `name` (String): The name of the virtual machine.
  - `cpu` (Number): The number of CPUs allocated to the virtual machine.
  - `memory` (Number): The amount of memory allocated to the virtual machine.
  - `disk_size_gb` (Number): The size of the disk in gigabytes.

## Usage

1. Set the values for the variables in the `variables.tf` file according to your requirements.

2. Initialize the Terraform configuration by running the following command:

   ```bash
   terraform init
