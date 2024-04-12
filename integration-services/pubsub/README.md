<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 0.13 |
| <a name="requirement_google"></a> [google](#requirement\_google) | >= 4.78, < 6 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | >= 4.78, < 6 |

## Example
```hcl
locals {
  project_vars = can(file("${get_terragrunt_dir()}/project.hcl")) ? read_terragrunt_config("project.hcl") : read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//integration-services/pubsub?ref=main"
}
include {
  path = find_in_parent_folders()
}

inputs = {
  topic      = "tf-topic-1"
  project_id = locals.project
  labels = {
    environment           = "dev2"
    owner                 = "ccoe-equinix-com"
    application           = "test-pubsub"
    costcenter            = "607"
    department            = "ccoe"
    projectname           = local.project
    projectcode           = local.project
    application-role      = "app"
    cloud-service-name    = "gcp"
    data-classification   = "internal"
    data-owner            = "ccoe"
    deployment-date       = "2024-02-27"
    software-version      = "not_applicable"
  }
  
  push_subscriptions = [
    {
      name                       = "push-subs-1"                                               // required
      ack_deadline_seconds       = 20                                                   // optional
      push_endpoint              = "https://fetch-projects-function-1-6bt2u3swva-uc.a.run.app"                                // required
      x-goog-version             = "v1beta1-1"                                            // optional
      oidc_service_account_email = "sa-cce-iac-database-gh01-nprd@eqx-helix-svc-act-uat.iam.gserviceaccount.com"                                     // optional
      audience                   = "example-1"                                            // optional
      expiration_policy          = "1209600s"                                           // optional
      dead_letter_topic          = "projects/analytics-poc-admin/topics/topictf" // optional
      max_delivery_attempts      = 5                                                    // optional
      maximum_backoff            = "600s"                                               // optional
      minimum_backoff            = "300s"                                               // optional
      filter                     = "attributes.domain = \"com\""                        // optional
      labels = {
        environment           = "dev2"
        owner                 = "ccoe-equinix-com"
        application           = "test-pubsub"
        costcenter            = "607"
        department            = "ccoe"
        projectname           = local.project
        projectcode           = local.project
        application-role      = "app"
        cloud-service-name    = "gcp"
        data-classification   = "internal"
        data-owner            = "ccoe"
        deployment-date       = "2024-02-27"
        software-version      = "not_applicable"
      }
    }
  ]
}

```

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [google_pubsub_subscription.pull_subscriptions](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/pubsub_subscription) | resource |
| [google_pubsub_subscription.push_subscriptions](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/pubsub_subscription) | resource |
| [google_pubsub_topic.topic](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/pubsub_topic) | resource |
| [google_project.project](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/project) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_bigquery_subscriptions"></a> [bigquery\_subscriptions](#input\_bigquery\_subscriptions) | The list of the Bigquery push subscriptions. | `list(map(string))` | `[]` | no |
| <a name="input_cloud_storage_subscriptions"></a> [cloud\_storage\_subscriptions](#input\_cloud\_storage\_subscriptions) | The list of the Cloud Storage push subscriptions. | `list(map(string))` | `[]` | no |
| <a name="input_create_subscriptions"></a> [create\_subscriptions](#input\_create\_subscriptions) | Specify true if you want to create subscriptions. | `bool` | `true` | no |
| <a name="input_create_topic"></a> [create\_topic](#input\_create\_topic) | Specify true if you want to create a topic. | `bool` | `true` | no |
| <a name="input_grant_token_creator"></a> [grant\_token\_creator](#input\_grant\_token\_creator) | Specify true if you want to add token creator role to the default Pub/Sub SA. | `bool` | `true` | no |
| <a name="input_labels"></a> [labels](#input\_labels) | Instance network tags for firewall rule targets. | `map(string)` | n/a | yes |
| <a name="input_message_storage_policy"></a> [message\_storage\_policy](#input\_message\_storage\_policy) | A map of storage policies. Default - inherit from organization's Resource Location Restriction policy. | `map(any)` | `{}` | no |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | The project ID to manage the Pub/Sub resources. | `string` | n/a | yes |
| <a name="input_pull_subscriptions"></a> [pull\_subscriptions](#input\_pull\_subscriptions) | The list of the pull subscriptions. | <pre>list(object({<br>    name                       = string<br>    ack_deadline_seconds       = number<br>    max_delivery_attempts      = number<br>    maximum_backoff            = string<br>    minimum_backoff            = string<br>    filter                     = string<br>    labels                     = map(string)<br>    enable_message_ordering    = string<br>    service_account            = string<br>    enable_exactly_once_delivery = string         <br>    }))</pre> | `[]` | no |
| <a name="input_push_subscriptions"></a> [push\_subscriptions](#input\_push\_subscriptions) | The list of the push subscriptions. | <pre>list(object({<br>    name                       = string<br>    ack_deadline_seconds       = number<br>    push_endpoint              = string<br>    x-goog-version             = string<br>    oidc_service_account_email = string<br>    audience                   = string<br>    expiration_policy          = string<br>    dead_letter_topic          = string<br>    max_delivery_attempts      = number<br>    maximum_backoff            = string<br>    minimum_backoff            = string<br>    filter                     = string<br>    labels                     = map(string)<br>}))</pre> | `[]` | no |
| <a name="input_schema"></a> [schema](#input\_schema) | Schema for the topic. | <pre>object({<br>    name       = string<br>    type       = string<br>    definition = string<br>    encoding   = string<br>  })</pre> | `null` | no |
| <a name="input_subscription_labels"></a> [subscription\_labels](#input\_subscription\_labels) | A map of labels to assign to every Pub/Sub subscription. | `map(string)` | `{}` | no |
| <a name="input_topic"></a> [topic](#input\_topic) | The Pub/Sub topic name. | `string` | n/a | yes |
| <a name="input_topic_kms_key_name"></a> [topic\_kms\_key\_name](#input\_topic\_kms\_key\_name) | The resource name of the Cloud KMS CryptoKey to be used to protect access to messages published on this topic. | `string` | `null` | no |
| <a name="input_topic_labels"></a> [topic\_labels](#input\_topic\_labels) | A map of labels to assign to the Pub/Sub topic. | `map(string)` | `{}` | no |
| <a name="input_topic_message_retention_duration"></a> [topic\_message\_retention\_duration](#input\_topic\_message\_retention\_duration) | The minimum duration in seconds to retain a message after it is published to the topic. | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_debug_push_subscriptions"></a> [debug\_push\_subscriptions](#output\_debug\_push\_subscriptions) | n/a |
<!-- END_TF_DOCS -->