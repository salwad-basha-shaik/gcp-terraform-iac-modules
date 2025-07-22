<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 0.13 |
| <a name="requirement_google"></a> [google](#requirement\_google) | >= 3.53, < 5.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | >= 3.53, < 5.0 |

## Example -to create project under folder
```hcl
terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//security/project?ref=main"
}

include {
  path = find_in_parent_folders()
}
inputs = {
project_id ="test-test-np"
project_name ="test-test-np"
parent_folder_id = "744431212832"
billing_account = "010X29-31CBCF-6BU3EF"
labels = {
    costcenter   = "614"
    department   = "test-test-np"
    projectname  = "test-test-np"
    projectcode  = "test-test-np"
    environment  = "dev"
    application  = "dcs-reporting"
    application-role = ""
    cloud-service-name = "gcp"
    data-classification = "internal"
    data-owner  = "test"
    deployment-date ="19-1-23"
    software-version =""
  }
parent_type="folders"
role_bindings = {
  "role_binding_1" = {
    role_name = "roles/viewer"
    members   = ["user:test@equinix.com"]
  }
}
services_to_enable = ["analyticshub.googleapis.com", "apigee.googleapis.com", "appengine.googleapis.com", "appengineflex.googleapis.com", "appenginereporting.googleapis.com", "artifactregistry.googleapis.com", "autoscaling.googleapis.com", "bigquery.googleapis.com", "bigqueryconnection.googleapis.com", "bigquerydatapolicy.googleapis.com", "bigquerydatatransfer.googleapis.com", "bigquerymigration.googleapis.com", "bigqueryreservation.googleapis.com", "bigquerystorage.googleapis.com", "cloudaicompanion.googleapis.com", "cloudapis.googleapis.com", "cloudasset.googleapis.com", "cloudbuild.googleapis.com", "cloudfunctions.googleapis.com", "cloudprofiler.googleapis.com", "cloudresourcemanager.googleapis.com", "cloudscheduler.googleapis.com", "cloudtrace.googleapis.com", "composer.googleapis.com", "compute.googleapis.com", "container.googleapis.com", "containeranalysis.googleapis.com", "containerfilesystem.googleapis.com", "containerregistry.googleapis.com", "containerscanning.googleapis.com", "dataflow.googleapis.com", "dataform.googleapis.com", "datapipelines.googleapis.com", "dataplex.googleapis.com", "datastore.googleapis.com", "deploymentmanager.googleapis.com", "dns.googleapis.com", "eventarc.googleapis.com", "gkebackup.googleapis.com", "iam.googleapis.com", "iamcredentials.googleapis.com", "iap.googleapis.com", "logging.googleapis.com", "monitoring.googleapis.com", "networkconnectivity.googleapis.com", "networkmanagement.googleapis.com", "osconfig.googleapis.com", "oslogin.googleapis.com", "pubsub.googleapis.com", "recommender.googleapis.com", "run.googleapis.com", "secretmanager.googleapis.com", "servicemanagement.googleapis.com", "servicenetworking.googleapis.com", "serviceusage.googleapis.com", "sql-component.googleapis.com", "sqladmin.googleapis.com", "storage-api.googleapis.com", "storage-component.googleapis.com", "storage.googleapis.com", "vpcaccess.googleapis.com"]

}
```

## Resources

| Name | Type |
|------|------|
| [google_project.new_project](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project) | resource |
| [google_project_iam_binding.my_binding](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_iam_binding) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_billing_account"></a> [billing\_account](#input\_billing\_account) | The ID of the billing account to associate this project with | `string` | n/a | yes |
| <a name="input_labels"></a> [labels](#input\_labels) | A set of key/value label pairs to assign to the project. | `map(string)` | `null` | no |
| <a name="input_org_id"></a> [org\_id](#input\_org\_id) | ID of the Organization | `string` | `null` | no |
| <a name="input_parent_folder_id"></a> [parent\_folder\_id](#input\_parent\_folder\_id) | ID of the parent folder | `string` | `null` | no |
| <a name="input_parent_type"></a> [parent\_type](#input\_parent\_type) | Type of the parent resource. One of `organizations` or `folders`. | `string` | `null` | no |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | ID of the project | `string` | n/a | yes |
| <a name="input_project_name"></a> [project\_name](#input\_project\_name) | Name of the project | `string` | n/a | yes |
| <a name="input_role_bindings"></a> [role\_bindings](#input\_role\_bindings) | List of role bindings | <pre>map(object({<br>    role_name = string<br>    members   = list(string)<br>  }))</pre> | `{}` | no |
| <a name="input_use_organization"></a> [use\_organization](#input\_use\_organization) | Set to true if the project is organized at the organization level, false if in a folder. | `bool` | `false` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_project_id"></a> [project\_id](#output\_project\_id) | ID of the created GCP project. |
<!-- END_TF_DOCS -->
