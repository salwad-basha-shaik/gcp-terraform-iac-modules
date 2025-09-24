# GKE Cluster Module

This module creates a Google Kubernetes Engine (GKE) cluster with enterprise standards.

## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.12.2 |
| <a name="requirement_google"></a> [google](#requirement\_google) | >= 4.42, < 6.0 |

## Cluster Modes

### GKE Autopilot (Default)
- Fully managed by Google Cloud
- Optimized for production workloads
- Built-in security and operational best practices
- Pay-per-pod pricing model

## Examples

### Autopilot Cluster (Recommended)

```hcl
terraform {
  source = "git::https://github.com/equinix-enterpriseapps/ccoe-gcp-iac-modules.git//gke?ref=main"
}

include {
  path = find_in_parent_folders()
}

inputs = {
  # Required Variables
  project_id   = "helix-platform-shared-dev"
  cluster_name = "autopilot-cluster-1"
  location     = "us-west1"
  platform     = "helix"
  environment  = "dev"

  # Network Configuration (shared networks)
  network                        = "projects/nonprod-shared-l2/global/networks/eqx-nonprod"
  subnetwork                     = "projects/nonprod-shared-l2/regions/us-west1/subnetworks/helix-kubernetes-dev"
  cluster_secondary_range_name   = "gke-pod-range"
  services_secondary_range_name  = "gke-service-range"

  # Private Cluster Configuration
  enable_private_endpoint           = true
  enable_master_authorized_networks = true
  master_authorized_networks        = [
    # Add your authorized networks here
    # {
    #   cidr_block   = "10.0.0.0/8"
    #   display_name = "internal-network"
    # }
  ]

  # Cluster Configuration
  release_channel           = "STABLE"
  binary_authorization_mode = "DISABLED"

  # Observability (Autopilot Enhanced Features)
  enable_cloud_trace        = true
  enable_managed_prometheus = true

  # Required Labels
  labels = {
    team-email         = "platform-team@equinix.com"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| **Required Variables** | | | | |
| platform | Name of the platform to which the cluster belongs | `string` | n/a | yes |
| environment | Environment for the cluster (dev, sit, uat, prod) | `string` | n/a | yes |
| project_id | The GCP project ID where the cluster will be created | `string` | n/a | yes |
| cluster_name | The name of the GKE cluster | `string` | n/a | yes |
| location | The location (region) for the GKE cluster | `string` | n/a | yes |
| labels | Map of labels including all 8 mandatory Equinix labels | `map(string)` | n/a | yes |
| **Network Configuration** | | | | |
| network | The VPC network to host the cluster in (full resource path) | `string` | n/a | yes |
| subnetwork | The subnetwork to host the cluster in (full resource path) | `string` | n/a | yes |
| cluster_secondary_range_name | The name of the secondary subnet range for pods | `string` | n/a | yes |
| services_secondary_range_name | The name of the secondary subnet range for services | `string` | n/a | yes |
| **Private Cluster Configuration** | | | | |
| enable_private_endpoint | Whether master's internal IP is used as cluster endpoint | `bool` | `true` | no |
| master_ipv4_cidr_block | IP range for hosted master network (auto-assigned if null) | `string` | `null` | no |
| enable_master_authorized_networks | Whether to enable master authorized networks | `bool` | `true` | no |
| master_authorized_networks | List of master authorized networks | `list(object)` | `[]` | no |
| **Cluster Configuration** | | | | |
| release_channel | The release channel for GKE cluster upgrades | `string` | `"STABLE"` | no |
| binary_authorization_mode | Binary authorization mode for the cluster | `string` | `"DISABLED"` | no |
| **Monitoring and Observability** | | | | |
| enable_cloud_trace | Whether to enable Cloud Trace for the cluster | `bool` | `true` | no |
| enable_managed_prometheus | Whether to enable managed Prometheus | `bool` | `true` | no |

## Autopilot Specific Features

When using this module, the cluster is configured as **GKE Autopilot by default** with these enhanced features:

### 🚀 **Automatic Management**
- **Node Management**: Google automatically provisions and manages nodes
- **Pod Optimization**: Pods are automatically right-sized for optimal resource usage
- **Security Hardening**: Built-in security best practices and compliance

### 📊 **Enhanced Observability** 
- **Cloud Trace Integration**: Distributed tracing for application performance monitoring
- **Advanced Datapath Observability**: Network-level metrics and monitoring
- **Managed Prometheus**: Fully managed Prometheus for metrics collection
- **System & Workload Monitoring**: Comprehensive logging and monitoring

### 🔒 **Security & Compliance**
- **Shielded Nodes**: Enabled by default for secure boot and integrity monitoring
- **Workload Identity**: Secure authentication between pods and Google Cloud services
- **Network Policies**: Pod-to-pod communication control
- **Private Cluster**: Nodes have only internal IP addresses

### 💰 **Cost Optimization**
- **Pay-per-Pod**: Only pay for the resources your pods request
- **Automatic Scaling**: Scale based on actual workload demands
- **Resource Optimization**: Google optimizes resource allocation automatically

## Outputs

| Name | Description |
|------|-------------|
| cluster_name | The name of the GKE cluster |
| cluster_location | The location of the cluster |
| cluster_endpoint | The IP address of the cluster master (sensitive) |
| cluster_ca_certificate | The public certificate for the cluster (sensitive) |
| workload_identity_pool | The Workload Identity pool for the cluster |

  # Cluster settings
  release_channel           = "REGULAR"
  binary_authorization_mode = "DISABLED"

  # Required labels
  labels = {
    owner               = "platform-team"
## Post-Deployment Steps

After the cluster is created, you may want to:

1. **Configure kubectl**:
   ```bash
   gcloud container clusters get-credentials CLUSTER_NAME --location=LOCATION --project=PROJECT_ID
   ```

2. **Install additional tools** (as needed):
   - Helm
   - Istio service mesh
   - Monitoring stack (Prometheus, Grafana)
   - GitOps tools (ArgoCD)

3. **Set up RBAC**: Configure Role-Based Access Control for your teams

4. **Configure Workload Identity**: Bind Kubernetes service accounts to Google service accounts

## Testing

See the `test/gke_autopilot/` directory for a complete test configuration example.

## Contributing

Please follow the established patterns in this repository when contributing:
- Include comprehensive variable validation
- Follow the mandatory labeling requirements
- Include detailed documentation
- Add examples for common use cases

```



## Required APIs

This module automatically enables the following APIs:
- `container.googleapis.com` - Kubernetes Engine API
- `compute.googleapis.com` - Compute Engine API
- `logging.googleapis.com` - Cloud Logging API
- `monitoring.googleapis.com` - Cloud Monitoring API

## Network Prerequisites

Before using this module, ensure you have:

1. **VPC Network**: A VPC network with appropriate subnets
2. **Secondary IP Ranges**: Configured secondary IP ranges for pods and services
3. **Firewall Rules**: Appropriate firewall rules for cluster communication
4. **NAT Gateway**: For private clusters, ensure NAT gateway is configured for external connectivity

## Security Considerations

- **Workload Identity**: Enabled by default for secure pod-to-GCP service authentication
- **Shielded Nodes**: Secure Boot and Integrity Monitoring enabled by default
- **Network Policies**: Enabled by default for pod-to-pod communication control
- **Private Clusters**: Recommended for production workloads
- **Binary Authorization**: Optional, can be enabled for container image security

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| cluster_name | The name of the GKE Autopilot cluster | `string` | n/a | yes |
| environment | Environment for the cluster (dev, sit, uat, prod) | `string` | n/a | yes |
| labels | Map of labels including mandatory Equinix labels | `map(string)` | n/a | yes |
| location | The location (region or zone) for the GKE cluster | `string` | n/a | yes |
| platform | Name of the platform to which the cluster belongs | `string` | n/a | yes |
| project_id | The GCP project ID where the cluster will be created | `string` | n/a | yes |
| cluster_secondary_range_name | The name of the secondary subnet range for pods | `string` | `null` | no |
| create_service_account | Whether to create a service account for cluster workloads | `bool` | `false` | no |
| enable_binary_authorization | Whether to enable Binary Authorization | `bool` | `false` | no |
| enable_dns_cache | Whether to enable DNS Cache (NodeLocal DNSCache) | `bool` | `true` | no |
| enable_filestore_csi | Whether to enable the Filestore CSI driver | `bool` | `false` | no |
| enable_integrity_monitoring | Whether to enable integrity monitoring for nodes | `bool` | `true` | no |
| enable_pod_security_policy | Whether to enable Pod Security Policy enforcement | `bool` | `false` | no |
| enable_private_cluster | Whether to create a private cluster | `bool` | `true` | no |
| enable_private_endpoint | Whether master's internal IP is used as cluster endpoint | `bool` | `false` | no |
| enable_secure_boot | Whether to enable Secure Boot for cluster nodes | `bool` | `true` | no |
| enable_vertical_pod_autoscaling | Whether to enable Vertical Pod Autoscaling | `bool` | `true` | no |
| logging_components | List of logging components to enable | `list(string)` | `["SYSTEM_COMPONENTS", "WORKLOADS"]` | no |
| maintenance_start_time | Start time for daily maintenance window (HH:MM format) | `string` | `null` | no |
| master_authorized_networks | List of master authorized networks | `list(object)` | `null` | no |
| master_ipv4_cidr_block | IP range for hosted master network | `string` | `"172.16.0.0/28"` | no |
| monitoring_components | List of monitoring components to enable | `list(string)` | `["SYSTEM_COMPONENTS", "WORKLOADS"]` | no |
| network | The VPC network to host the cluster in | `string` | `"default"` | no |
| release_channel | The release channel for GKE cluster upgrades | `string` | `"REGULAR"` | no |
| service_account_roles | List of IAM roles for the created service account | `list(string)` | `[...]` | no |
| services_secondary_range_name | The name of the secondary subnet range for services | `string` | `null` | no |
| subnetwork | The subnetwork to host the cluster in | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| cluster_ca_certificate | The public certificate that is the root of trust for the cluster |
| cluster_config | Kubernetes cluster configuration for kubectl |
| cluster_endpoint | The IP address of the cluster master |
| cluster_id | The ID of the GKE Autopilot cluster |
| cluster_ipv4_cidr_block | The IP address range of the Kubernetes pods |
| cluster_location | The location of the cluster |
| cluster_master_version | The current version of the master in the cluster |
| cluster_name | The name of the GKE Autopilot cluster |
| cluster_network | The name of the VPC network the cluster is connected to |
| cluster_subnetwork | The name of the subnetwork the cluster is connected to |
| service_account_email | The email address of the created service account |
| service_account_name | The name of the created service account |
| services_ipv4_cidr_block | The IP address range of the Kubernetes services |
| workload_identity_pool | The Workload Identity pool for the cluster |