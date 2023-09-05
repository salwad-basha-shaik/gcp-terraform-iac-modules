<!-- BEGIN_TF_DOCS -->
## Requirements

This module is used to create compute instances using google_compute_instance. It supports creating:

- Multiple VMs with same configurations
- Multiple VMs with different configurations
- Zonal Disk
- Regional Disk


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
project_id = "analytics-poc-admin"
region     = "us-east1"
zone       = "us-east1-b"

vm = [
  {
    instance_type = "e2-standard-8"
    instance_count = 3
    platform = "ccoe"
    os_type = "lx"
    application = "ghr"
    environment = "d"
    user          = "test-user1"
    network_interfaces = [
      {
        network    = "projects/analytics-poc-admin/global/networks/ccoe-vpc-test" # virtual network name or self_link
        subnetwork = "projects/analytics-poc-admin/regions/us-east1/subnetworks/ccoe-gke-subnet"
        nat        = false
        addresses  = null # have two keys internal and external. internal = private_ip address external = public_ip address eg. mentioned below. If set to null they will be auto assigned. external_ip is only assigned if nat is true.
      }
    ]

    attached_disks = [
    
    ]

    boot_disk = {
      image = "projects/gcp-admin-proj/global/images/eqx-cis1-rhel85-image-v1-1"
      type  = "pd-ssd" #pd-standard, pd-balanced or pd-ssd
      size  = 60
    }
    labels = {
      application = "testing"
      owner = "alok"
      environment = "dev"
    }
    tags = {
      costcenter = "dev"
    }    
  },
  {
    instance_count = 3
    platform = "ccoe"
    os_type = "lx"
    application = "ghr"
    environment = "d"
    instance_type = "e2-medium"
    user          = "test-user1"
    network_interfaces = [
      {
        network    = "projects/analytics-poc-admin/global/networks/ccoe-vpc-test" # virtual network name or self_link
        subnetwork = "projects/analytics-poc-admin/regions/us-east1/subnetworks/ccoe-gke-subnet"
        nat        = false # nat is false external_ip is not assigned to vm. if true external_ip address is assigned to vm.
        addresses  = null # have two keys internal and external. internal = private_ip address external = public_ip address eg. mentioned below. If set to null they will be auto assigned. external_ip is only assigned if nat is true.
      }
    ]

    attached_disks = [
    
    ]

    boot_disk = {
      image = "projects/gcp-admin-proj/global/images/eqx-cis1-rhel85-image-v1-1"
      type  = "pd-ssd" #pd-standard, pd-balanced or pd-ssd
      size  = 60
    }
    labels = {
    costcenter   = "607"
    department   = "ccoe"
    projectname  = "analytic-poc-admin"
    projectcode  = "analytic-poc-admin"
    environment  = "dev"
    application  = "helix"
    application-role = "app"
    cloud-service-name = "gcp"
    data-classification = "internal"
    data-owner  = "alkumar"
    deployment-date ="01-08-2023"
    software-version ="3-1"
    }
  }
]
}

```

## Resources

| Name | Type |
|------|------|
| [google_compute_disk.disks](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_disk) | resource |
| [google_compute_instance.vm](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_instance) | resource |
| [google_compute_region_disk.disks](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_region_disk) | resource |


## Inputs

The following table lists the inputs that can be configured in the `variables.tf` file:

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `instance_count` | Number of instances to create | `number` | | Yes |
| `platform` | The platform of the instance | `string` | | Yes |
| `os_type` | Operating system type | `string` | | Yes |
| `application` | The application name | `string` | | Yes |
| `environment` | The environment where the instance is deployed | `string` | | Yes |
| `attached_disk_defaults` | Default configuration for attached disks | `object` | | Yes |
| `attached_disks` | List of attached disks | `list(object)` | | Yes |
| `boot_disk` | Boot disk configuration | `object` | | Yes |
| `boot_disk_delete` | Whether to delete the boot disk when deleting the instance | `bool` | | Yes |
| `can_ip_forward` | Whether the instance can forward IP packets | `bool` | | Yes |
| `confidential_compute` | Enable confidential computing for the instance | `bool` | | Yes |
| `description` | Description of the instance | `string` | | Yes |
| `enable_display` | Enable display for the instance | `bool` | | Yes |
| `hostname` | The hostname of the instance | `string` | | Yes |
| `instance_type` | Type of instance | `string` | | Yes |
| `labels` | Labels to apply to the instance | `map(string)` | | Yes |
| `min_cpu_platform` | Minimum CPU platform for the instance | `string` | | Yes |
| `network_interface_options` | Options for the network interface | `map(object)` | | Yes |
| `network_interfaces` | List of network interfaces | `list(object)` | | Yes |
| `options` | Additional options for the instance | `object` | | Yes |
| `project_id` | The ID of the Google Cloud project | `string` | | Yes |
| `scratch_disks` | List of scratch disks | `object` | | Yes |
| `service_account_email` | Email address of the service account | `string` | | Yes |
| `service_account_scopes` | Scopes for the service account | `list(string)` | | Yes |
| `shielded_config` | Shielded instance configuration | `object` | | Yes |
| `labels` | Tags that are mandatory for the instance | `object` | | Yes |
| `region` | The region where the instance is located | `string` | | Yes |
| `zone` | The zone where the instance is located | `string` | | Yes |


## Outputs

No outputs.