<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.3 |
| <a name="requirement_google"></a> [google](#requirement\_google) | < 5.0 |
| <a name="requirement_google-beta"></a> [google-beta](#requirement\_google-beta) | < 5.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | < 5.0 |

## ## Examples
```hcl
locals {
  project_vars     = read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//serverless/cloud_function?ref=main"
}
include {
  path = find_in_parent_folders()
}
inputs = {
  function_name  = "function_test"
  project_id     = local.project
  function_location       = "us-central1"
  runtime        = "python38"
  entrypoint     = "hello_http"
  storage_source = {
    bucket      = "ccoe-helix-testingmodule18-dev"
    object      = "sample_function_py.zip"
    generation  = null
  }
  labels = {
    costcenter   = "607"
    department   = "ccoe"
    projectname  = "ccoe-testnew-project-module123"
    projectcode  = "ccoe-testnew-project-module123"
    environment  = "dev"
    application  = "helix"
    application-role = "app"
    cloud-service-name = "gcp"
    data-classification = "internal"
    data-owner  = "test"
    deployment-date ="11-2-23"
    software-version =""
  }
}

```

## Resources

| Name | Type |
|------|------|
| [google_cloudfunctions2_function.function](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/cloudfunctions2_function) | resource |
| [google_cloudfunctions2_function_iam_member.developers](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/cloudfunctions2_function_iam_member) | resource |
| [google_cloudfunctions2_function_iam_member.invokers](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/cloudfunctions2_function_iam_member) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_build_env_variables"></a> [build\_env\_variables](#input\_build\_env\_variables) | User-provided build-time environment variables | `map(string)` | `null` | no |
| <a name="input_description"></a> [description](#input\_description) | Short description of the function | `string` | `null` | no |
| <a name="input_docker_repository"></a> [docker\_repository](#input\_docker\_repository) | User managed repository created in Artifact Registry optionally with a customer managed encryption key. | `string` | `null` | no |
| <a name="input_entrypoint"></a> [entrypoint](#input\_entrypoint) | The name of the function (as defined in source code) that will be executed. Defaults to the resource name suffix, if not specified | `string` | n/a | yes |
| <a name="input_event_trigger"></a> [event\_trigger](#input\_event\_trigger) | Event triggers for the function | <pre>object({<br>    trigger_region        = optional(string)<br>    event_type            = string<br>    service_account_email = string<br>    pubsub_topic          = optional(string)<br>    retry_policy          = string<br>    event_filters = optional(set(object({<br>      attribute       = string<br>      attribute_value = string<br>      operator        = optional(string)<br>    })))<br>  })</pre> | `null` | no |
| <a name="input_function_location"></a> [function\_location](#input\_function\_location) | The location of this cloud function | `string` | n/a | yes |
| <a name="input_function_name"></a> [function\_name](#input\_function\_name) | A user-defined name of the function | `string` | n/a | yes |
| <a name="input_labels"></a> [labels](#input\_labels) | A set of key/value label pairs associated with this Cloud Function | `map(string)` | `null` | no |
| <a name="input_members"></a> [members](#input\_members) | Cloud Function Invoker and Developer roles for Users/SAs. Key names must be developers and/or invokers | `map(list(string))` | `{}` | no |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | Project ID to create Cloud Function | `string` | n/a | yes |
| <a name="input_repo_source"></a> [repo\_source](#input\_repo\_source) | Get the source from this location in a Cloud Source Repository | <pre>object({<br>    project_id   = optional(string)<br>    repo_name    = string<br>    branch_name  = string<br>    dir          = optional(string)<br>    tag_name     = optional(string)<br>    commit_sha   = optional(string)<br>    invert_regex = optional(bool, false)<br>  })</pre> | `null` | no |
| <a name="input_runtime"></a> [runtime](#input\_runtime) | The runtime in which to run the function. | `string` | n/a | yes |
| <a name="input_service_config"></a> [service\_config](#input\_service\_config) | Details of the service | <pre>object({<br>    max_instance_count    = optional(string, 100)<br>    min_instance_count    = optional(string, 1)<br>    available_cpu         = optional(string, 0.167)<br>    available_memory      = optional(string, "256M")<br>    timeout_seconds       = optional(string, 60)<br>    runtime_env_variables = optional(map(string), null)<br>    runtime_secret_env_variables = optional(set(object({<br>      key_name   = string<br>      project_id = optional(string)<br>      secret     = string<br>      version    = string<br>    })), null)<br>    secret_volumes = optional(set(object({<br>      mount_path = string<br>      project_id = optional(string)<br>      secret     = string<br>      versions = set(object({<br>        version = string<br>        path    = string<br>      }))<br>    })), null)<br>    vpc_connector                  = optional(string, null)<br>    vpc_connector_egress_settings  = optional(string, null)<br>    ingress_settings               = optional(string, null)<br>    service_account_email          = optional(string, null)<br>    all_traffic_on_latest_revision = optional(bool, true)<br>  })</pre> | `{}` | no |
| <a name="input_storage_source"></a> [storage\_source](#input\_storage\_source) | Get the source from this location in Google Cloud Storage | <pre>object({<br>    bucket     = string<br>    object     = string<br>    generation = optional(string, null)<br>  })</pre> | `null` | no |
| <a name="input_worker_pool"></a> [worker\_pool](#input\_worker\_pool) | Name of the Cloud Build Custom Worker Pool that should be used to build the function. | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_function_name"></a> [function\_name](#output\_function\_name) | Name of the Cloud Function (Gen 2) |
| <a name="output_function_uri"></a> [function\_uri](#output\_function\_uri) | URI of the Cloud Function (Gen 2) |
<!-- END_TF_DOCS -->
