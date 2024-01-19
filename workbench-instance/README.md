<!-- BEGIN_TF_DOCS -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | n/a |

## Modules
```hcl
locals {
  project_vars     = read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//workbench-instance?ref=main"
}

include {
  path = find_in_parent_folders()
}
inputs = {
 instance_name = "test-wbinstance-xy12"
 instance_location = "us-west1-b"
 machine_type = "e2-standard-4"
 project = local.project
 service_account_email = "sa-hlx-magneto-vai-dev@eqx-helix-svc-act-dev.iam.gserviceaccount.com"
 boot_disk_type = "PD_SSD"
 boot_disk_size_gb = 150
 data_disk_size_gb = 100
 data_disk_type = "PD_SSD"
 network = "projects/nonprod-shared-l2/global/networks/eqx-nonprod"
 subnet = "projects/nonprod-shared-l2/regions/us-west1/subnetworks/eqx-helix-ds-dev"
 enable_ip_forwarding = false
 disable_proxy_access = false
 project_id = "helix-ds-magneto-dev"
 instance_owners = ["sa-hlx-magneto-vai-dev@eqx-helix-svc-act-dev.iam.gserviceaccount.com"]
 labels = {
    costcenter   = "607"
    department   = "ccoe"
    projectname  = "helix-ds-magneto-dev"
    projectcode  = "helix-ds-magneto-dev"
    environment  = "dev"
    application  = "helix"
    application-role = "app"
    cloud-service-name = "gcp"
    data-classification = "internal"
    owner = "lukasz"
    data-owner  = "sa-hlx-magneto-vai-dev"
    deployment-date =""
    software-version =""
  }
 tags = ["abc", "def"]
 metadata = {
      terraform = "true"
     # enable-idle-shutdown = "true"
      idle-timeout-seconds= "16000"
      post-startup-script = "gs://post-script/post_startup_script.sh"
    }

  }
```
## Resources

| Name | Type |
|------|------|
| [google_workbench_instance.instance](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/workbench_instance) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_accelerator_core_count"></a> [accelerator\_core\_count](#input\_accelerator\_core\_count) | Count cores of accelerator. | `number` | `1` | no |
| <a name="input_accelerator_type"></a> [accelerator\_type](#input\_accelerator\_type) | Type of accelerator. Possible values are ACCELERATOR\_TYPE\_UNSPECIFIED, NVIDIA\_TESLA\_K80, NVIDIA\_TESLA\_P100, NVIDIA\_TESLA\_V100, NVIDIA\_TESLA\_P4, NVIDIA\_TESLA\_T4, NVIDIA\_TESLA\_T4\_VWS, NVIDIA\_TESLA\_P100\_VWS, NVIDIA\_TESLA\_P4\_VWS, NVIDIA\_TESLA\_A100, TPU\_V2, and TPU\_V3 | `string` | `"ACCELERATOR_TYPE_UNSPECIFIED"` | no |
| <a name="input_boot_disk_size_gb"></a> [boot\_disk\_size\_gb](#input\_boot\_disk\_size\_gb) | The size of the boot disk in GB attached to notebook instances, up to a maximum of 64 TB. The minimum recommended value is 100GB. | `number` | `150` | no |
| <a name="input_boot_disk_type"></a> [boot\_disk\_type](#input\_boot\_disk\_type) | Boot disk type for notebook instances. Possible values are DISK\_TYPE\_UNSPECIFIED, PD\_STANDARD, PD\_SSD and PD\_BALANCED | `string` | `"PD_SSD"` | no |
| <a name="input_data_disk_size_gb"></a> [data\_disk\_size\_gb](#input\_data\_disk\_size\_gb) | The size of the data disk in GB attached to notebook instances, up to a maximum of 64 TB. You can choose the size of the data disk based on how big your notebooks and data are. | `number` | `100` | no |
| <a name="input_data_disk_type"></a> [data\_disk\_type](#input\_data\_disk\_type) | data disk type for notebook instances. Possible values are DISK\_TYPE\_UNSPECIFIED, PD\_STANDARD, PD\_SSD and PD\_BALANCED | `string` | `"PD_SSD"` | no |
| <a name="input_disable_proxy_access"></a> [disable\_proxy\_access](#input\_disable\_proxy\_access) | Whether to disable proxy access for the Google Workbench instance. | `bool` | `false` | no |
| <a name="input_disable_public_ip"></a> [disable\_public\_ip](#input\_disable\_public\_ip) | Whether to disable the public IP for the Google Workbench instance. | `bool` | `true` | no |
| <a name="input_enable_ip_forwarding"></a> [enable\_ip\_forwarding](#input\_enable\_ip\_forwarding) | Whether to enable IP forwarding for the Google Workbench instance. | `bool` | `false` | no |
| <a name="input_instance_location"></a> [instance\_location](#input\_instance\_location) | Location of the Google Workbench instance. | `string` | `"us-west1-b"` | no |
| <a name="input_instance_name"></a> [instance\_name](#input\_instance\_name) | Name of the Google Workbench instance. | `string` | n/a | yes |
| <a name="input_instance_owners"></a> [instance\_owners](#input\_instance\_owners) | List of instance owners for the Google Workbench instance. | `list(string)` | `null` | no |
| <a name="input_labels"></a> [labels](#input\_labels) | Labels for the Google Workbench instance. | <pre>object({<br>    costcenter   = string<br>    department   = string<br>    projectname  = string<br>    projectcode  = string<br>    environment  = string<br>    application  = string<br>    application-role = string<br>    cloud-service-name = string<br>    data-classification = string<br>    data-owner  = string<br>    deployment-date = string<br>    software-version = string<br>    owner = string<br>  })</pre> | n/a | yes |
| <a name="input_machine_type"></a> [machine\_type](#input\_machine\_type) | The Notebook Instance's machine type | `string` | `"e2-standard-4"` | no |
| <a name="input_metadata"></a> [metadata](#input\_metadata) | Custom metadata to apply to this instance. | `map(string)` | `null` | no |
| <a name="input_network"></a> [network](#input\_network) | Network for the Google Workbench instance. | `string` | n/a | yes |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | The ID of the project to create the Workbench instance in. | `string` | n/a | yes |
| <a name="input_service_account_email"></a> [service\_account\_email](#input\_service\_account\_email) | Service account email for the notebook instance | `string` | n/a | yes |
| <a name="input_subnet"></a> [subnet](#input\_subnet) | Subnet for the Google Workbench instance. | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | List of Compute Engine tags to add to Google Workbench instance. | `list(string)` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_workbench_instance_id"></a> [workbench\_instance\_id](#output\_workbench\_instance\_id) | n/a |
<!-- END_TF_DOCS -->