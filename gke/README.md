<!-- BEGIN_TF_DOCS -->
## Requirements

This module is used to create Google Cloud Platform Kubernetes Engine cluster using google_container_cluster. It supports creating:

- Create a Standard GKE cluster with the provided addons
- Create a Autopilot GKE cluster with the provided addons


| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 0.13 |
| <a name="requirement_google"></a> [google](#requirement\_google) | >= 4.42, < 5.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | >= 4.42, < 5.0 |

## Usage

```hcl
inputs = {
  project_id                     = "analytics-poc-admin"
  region                         = "us-central1"
  gke_cluster_name               = "ccoe-gke-cluster-01"
  gke_cluster_vpc_name           = "ccoe-vpc-test"
  gke_cluster_subnet_name        = "ccoe-gke-subnet"
  master_cidr_blocks             = "10.128.0.0/20"

  resource_labels = {
    env = "development"
  }
  #enable_private_endpoint       = true
  #enable_private_nodes          = true
  master_ipv4_cidr_block        = "10.123.168.32/28"
  cluster_secondary_range_name  = "ccoe-gke-pods"
  services_secondary_range_name = "ccoe-gke-services"

  gke_mode = "standard"
  ## GKE standard varabieles####
  gke_cluster_initial_node_count = 1
  gke_cluster_machine_type       = "e2-medium"
  gke_cluster_disk_size_gb       = 50
  gke_cluster_service_account    = "default"
  gke_cluster_instance_tags      = ["ccoe-tag-1", "ccoe-tag-2"]
  gke_cluster_node_pool_name     = "ccoe-node-pool"
  min_node_count                 = 1
  max_node_count                 = 3
  namespace                      = "ccoe-app"
}
```


## Inputs

The following table lists the inputs that can be configured in the `variables.tf` file:

| Name                           | Description                                           | Type              | Default | Required |
|--------------------------------|-------------------------------------------------------|-------------------|---------|:--------:|
| `gke_cluster_service_account`  | Service account for the GKE cluster                   | `string`          |         |    Yes   |
| `gke_cluster_disk_size_gb`     | Disk size in GB for GKE cluster nodes                 | `number`          |         |    Yes   |
| `gke_cluster_machine_type`     | Machine type for GKE cluster nodes                    | `string`          |         |    Yes   |
| `gke_cluster_node_pool_name`   | Name of the GKE cluster node pool                     | `string`          |         |    Yes   |
| `max_node_count`               | Maximum number of nodes in the GKE cluster node pool  | `number`          |         |    Yes   |
| `min_node_count`               | Minimum number of nodes in the GKE cluster node pool  | `number`          |         |    Yes   |
| `cluster_maintenance_exclusions` | List of cluster maintenance exclusions              | `list(object({    |         |    Yes   |
|                                |                                                     |   `exclusion_name` = `string` | |          |
|                                |                                                     |   `start_time`     = `string` | |          |
|                                |                                                     |   `end_time`       = `string` | |          |
|                                |                                                     |   `scope`          = `string` | |          |
| `recurring_window`             | Recurring window configuration                       | `object({         |         |    Yes   |
|                                |                                                     |   `start_time`     = `string` | |          |
|                                |                                                     |   `end_time`       = `string` | |          |
|                                |                                                     |   `recurrence`     = `string` | |          |
| `master_authorized_networks`   | List of authorized networks for the GKE master        | `list(object({    |         |    Yes   |
|                                |                                                     |   `cidr_block`     = `string` | |          |
|                                |                                                     |   `display_name`   = `string` | |          |
| `resource_labels`              | Labels for the GKE cluster resources                  | `string`          |         |    Yes   |
| `enable_private_nodes`         | Enable private nodes in the GKE cluster               | `bool`            |         |    Yes   |
| `enable_private_endpoint`      | Enable private endpoint for the GKE cluster           | `bool`            |         |    Yes   |
| `services_secondary_range_name` | Secondary range name for services in the GKE cluster | `string`          |         |    Yes   |
| `cluster_secondary_range_name` | Secondary range name for the GKE cluster              | `string`          |         |    Yes   |
| `gke_cluster_subnet_name`      | Name of the subnet for the GKE cluster                | `string`          |         |    Yes   |
| `gke_cluster_initial_node_count` | Initial number of nodes in the GKE cluster node pool | `number`          |         |    Yes   |
| `region`                       | Region where the GKE cluster is located               | `string`          |         |    Yes   |
| `project_id`                   | The ID of the Google Cloud project                    | `string`          |         |    Yes   |
| `gke_cluster_name`             | Name of the GKE cluster                               | `string`          |         |    Yes   |


## Outputs

No outputs.