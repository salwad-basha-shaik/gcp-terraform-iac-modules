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
| <a name="provider_google"></a> [google](#provider\_google) | n/a |

## Usage

```hcl
inputs = {
  project_id                     = "analytics-poc-admin"
  region                         = "us-west1"
  gke_cluster_name               = "ccoe-gke-cluster-01"
  gke_cluster_vpc_name           = "ccoe-vpc-test3"
  gke_cluster_subnet_name        = "ccoe-subnet"
  master_cidr_blocks             = "10.239.67.0/25"

  labels = {
    environment           = "dev"
    owner                 = "ccoe-equinix-com"
    application           = "test"
    costcenter            = "607"
    department            = "ccoe"
    projectname           = "analytics-poc-admin"
    projectcode           = "analytics-poc-admin"
    application-role      = "app"
    cloud-service-name    = "gcp"
    data-classification   = "internal"
    data-owner            = "ccoe"
    deployment-date       = "2024-02-28"
    software-version      = "not_applicable"
  }
  master_ipv4_cidr_block        = "10.205.177.128/28"
  cluster_secondary_range_name  = "gke-pods"
  services_secondary_range_name = "ccoe-services"

  gke_mode = "standard"
  gke_cluster_initial_node_count = 1
  node_pools = [
    {
      name                      = "node-pool-0"
      machine_type              = "e2-medium"
      node_locations            = "us-central1-b,us-central1-c"
      min_count                 = 1
      max_count                 = 100
      local_ssd_count           = 0
      spot                      = false
      disk_size_gb              = 100
      disk_type                 = "pd-standard"
      image_type                = "COS_CONTAINERD"
      enable_gcfs               = false
      enable_gvnic              = false
      logging_variant           = "DEFAULT"
      auto_repair               = true
      auto_upgrade              = true
      service_account           = "sa-cce-iac-compute-gh01-nprd@eqx-helix-svc-act-uat.iam.gserviceaccount.com"
      preemptible               = false
      initial_node_count        = 80
    },
    {
      name                      = "node-pool-1"
      machine_type              = "e2-medium"
      node_locations            = "us-central1-b,us-central1-c"
      min_count                 = 1
      max_count                 = 100
      local_ssd_count           = 0
      spot                      = false
      disk_size_gb              = 100
      disk_type                 = "pd-standard"
      image_type                = "COS_CONTAINERD"
      enable_gcfs               = false
      enable_gvnic              = false
      logging_variant           = "DEFAULT"
      auto_repair               = true
      auto_upgrade              = true
      service_account           = "sa-cce-iac-compute-gh01-nprd@eqx-helix-svc-act-uat.iam.gserviceaccount.com"
      preemptible               = false
      initial_node_count        = 80
    },    
  ]

  node_pools_oauth_scopes = {
    all = [
      "https://www.googleapis.com/auth/logging.write",
      "https://www.googleapis.com/auth/monitoring",
    ]
  }

  node_pools_labels = {
    all = {}

    default-node-pool = {
      default-node-pool = true
    }
  }

  node_pools_metadata = {
    all = {}

    default-node-pool = {
      node-pool-metadata-custom-value = "my-node-pool"
    }
  }

  node_pools_taints = {
    all = []

    default-node-pool = [
      {
        key    = "default-node-pool"
        value  = true
        effect = "PREFER_NO_SCHEDULE"
      },
    ]
  }

  node_pools_tags = {
    all = []

    default-node-pool = [
      "default-node-pool",
    ]
  }

}

```


## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [google_container_cluster.gke_cluster_autopilot](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/container_cluster) | resource |
| [google_container_cluster.gke_cluster_standard](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/container_cluster) | resource |
| [google_container_node_pool.pools](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/container_node_pool) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_cluster_maintenance_exclusions"></a> [cluster\_maintenance\_exclusions](#input\_cluster\_maintenance\_exclusions) | List of maintenance exclusions for the GKE cluster. | <pre>list(object({<br>    exclusion_name = string<br>    start_time     = string<br>    end_time       = string<br>    scope          = string<br>  }))</pre> | `[]` | no |
| <a name="input_cluster_secondary_range_name"></a> [cluster\_secondary\_range\_name](#input\_cluster\_secondary\_range\_name) | The secondary range name for the cluster IP address range | `string` | `"ccoe-gke-pods"` | no |
| <a name="input_create_service_account"></a> [create\_service\_account](#input\_create\_service\_account) | Defines if service account specified to run nodes should be created. | `bool` | `true` | no |
| <a name="input_disable_legacy_metadata_endpoints"></a> [disable\_legacy\_metadata\_endpoints](#input\_disable\_legacy\_metadata\_endpoints) | Disable the /0.1/ and /v1beta1/ metadata server endpoints on the node. Changing this value will cause all node pools to be recreated. | `bool` | `true` | no |
| <a name="input_enable_private_endpoint"></a> [enable\_private\_endpoint](#input\_enable\_private\_endpoint) | Whether to enable private endpoint for the GKE cluster | `bool` | `true` | no |
| <a name="input_enable_private_nodes"></a> [enable\_private\_nodes](#input\_enable\_private\_nodes) | Whether to enable private nodes for the GKE cluster | `bool` | `true` | no |
| <a name="input_gke_cluster_initial_node_count"></a> [gke\_cluster\_initial\_node\_count](#input\_gke\_cluster\_initial\_node\_count) | Enables or disables deletion protection for the GKE cluster. | `number` | `1` | no |
| <a name="input_gke_cluster_name"></a> [gke\_cluster\_name](#input\_gke\_cluster\_name) | The name of the GKE cluster | `string` | n/a | yes |
| <a name="input_gke_cluster_service_account"></a> [gke\_cluster\_service\_account](#input\_gke\_cluster\_service\_account) | The service account to associate with the GKE nodes | `string` | `null` | no |
| <a name="input_gke_cluster_subnet_name"></a> [gke\_cluster\_subnet\_name](#input\_gke\_cluster\_subnet\_name) | The subnet name for the GKE cluster | `string` | n/a | yes |
| <a name="input_gke_cluster_vpc_name"></a> [gke\_cluster\_vpc\_name](#input\_gke\_cluster\_vpc\_name) | The VPC network name for the GKE cluster | `string` | n/a | yes |
| <a name="input_gke_mode"></a> [gke\_mode](#input\_gke\_mode) | The name of the GKE node pool | `string` | n/a | yes |
| <a name="input_master_authorized_networks"></a> [master\_authorized\_networks](#input\_master\_authorized\_networks) | List of master authorized networks. If none are provided, disallow external access (except the cluster node IPs, which GKE automatically whitelists). | `list(object({ cidr_block = string, display_name = string }))` | `[]` | no |
| <a name="input_master_ipv4_cidr_block"></a> [master\_ipv4\_cidr\_block](#input\_master\_ipv4\_cidr\_block) | The CIDR block for the master IP address range | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | The name of the cluster (required) | `string` | `"default-node-pool"` | no |
| <a name="input_node_metadata"></a> [node\_metadata](#input\_node\_metadata) | Specifies how node metadata is exposed to the workload running on the node | `string` | `"GKE_METADATA"` | no |
| <a name="input_node_pools"></a> [node\_pools](#input\_node\_pools) | List of maps containing node pools | `list(map(any))` | <pre>[<br>  {<br>    "name": "default-node-pool"<br>  }<br>]</pre> | no |
| <a name="input_node_pools_labels"></a> [node\_pools\_labels](#input\_node\_pools\_labels) | Map of maps containing node labels by node-pool name | `map(map(string))` | <pre>{<br>  "all": {},<br>  "default-node-pool": {}<br>}</pre> | no |
| <a name="input_node_pools_linux_node_configs_sysctls"></a> [node\_pools\_linux\_node\_configs\_sysctls](#input\_node\_pools\_linux\_node\_configs\_sysctls) | Map of maps containing linux node config sysctls by node-pool name | `map(map(string))` | <pre>{<br>  "all": {},<br>  "default-node-pool": {}<br>}</pre> | no |
| <a name="input_node_pools_metadata"></a> [node\_pools\_metadata](#input\_node\_pools\_metadata) | Map of maps containing node metadata by node-pool name | `map(map(string))` | <pre>{<br>  "all": {},<br>  "default-node-pool": {}<br>}</pre> | no |
| <a name="input_node_pools_oauth_scopes"></a> [node\_pools\_oauth\_scopes](#input\_node\_pools\_oauth\_scopes) | Map of lists containing node oauth scopes by node-pool name | `map(list(string))` | <pre>{<br>  "all": [<br>    "https://www.googleapis.com/auth/cloud-platform"<br>  ],<br>  "default-node-pool": []<br>}</pre> | no |
| <a name="input_node_pools_resource_labels"></a> [node\_pools\_resource\_labels](#input\_node\_pools\_resource\_labels) | Map of maps containing resource labels by node-pool name | `map(map(string))` | <pre>{<br>  "all": {},<br>  "default-node-pool": {}<br>}</pre> | no |
| <a name="input_node_pools_tags"></a> [node\_pools\_tags](#input\_node\_pools\_tags) | Map of lists containing node network tags by node-pool name | `map(list(string))` | <pre>{<br>  "all": [],<br>  "default-node-pool": []<br>}</pre> | no |
| <a name="input_node_pools_taints"></a> [node\_pools\_taints](#input\_node\_pools\_taints) | Map of lists containing node taints by node-pool name | `map(list(object({ key = string, value = string, effect = string })))` | <pre>{<br>  "all": [],<br>  "default-node-pool": []<br>}</pre> | no |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | The ID of the Google Cloud project | `string` | n/a | yes |
| <a name="input_recurring_window"></a> [recurring\_window](#input\_recurring\_window) | n/a | <pre>object({<br>    start_time = string<br>    end_time   = string<br>    recurrence = string<br>  })</pre> | <pre>{<br>  "end_time": "2023-07-31",<br>  "recurrence": "daily",<br>  "start_time": "2023-07-01"<br>}</pre> | no |
| <a name="input_region"></a> [region](#input\_region) | The region of the GKE cluster | `string` | n/a | yes |
| <a name="input_regional"></a> [regional](#input\_regional) | Whether is a regional cluster (zonal cluster if set false. WARNING: changing this after cluster creation is destructive!) | `bool` | `true` | no |
| <a name="input_release_channel"></a> [release\_channel](#input\_release\_channel) | The release channel of this cluster. Accepted values are `UNSPECIFIED`, `RAPID`, `REGULAR` and `STABLE`. Defaults to `REGULAR`. | `string` | `"REGULAR"` | no |
| <a name="input_resource_labels"></a> [resource\_labels](#input\_resource\_labels) | Instance network tags for firewall rule targets. | `map(string)` | n/a | yes |
| <a name="input_service_account"></a> [service\_account](#input\_service\_account) | The service account to run nodes as if not overridden in `node_pools`. The create\_service\_account variable default value (true) will cause a cluster-specific service account to be created. This service account should already exists and it will be used by the node pools. If you wish to only override the service account name, you can use service\_account\_name variable. | `string` | `""` | no |
| <a name="input_services_secondary_range_name"></a> [services\_secondary\_range\_name](#input\_services\_secondary\_range\_name) | The secondary range name for the service IP address range | `string` | `"ccoe-gke-services"` | no |
| <a name="input_timeouts"></a> [timeouts](#input\_timeouts) | Timeout for cluster operations. | `map(string)` | `{}` | no |
| <a name="input_zones"></a> [zones](#input\_zones) | The zones to host the cluster in (optional if regional cluster / required if zonal) | `list(string)` | `[]` | no |

## Outputs

No outputs.
