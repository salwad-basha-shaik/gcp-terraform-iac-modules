<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.0 |
| <a name="requirement_google"></a> [google](#requirement\_google) | >= 4.0, <6 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | >= 4.0, <6 |

## Example

```hcl
for Pager duty notification channel:

locals {
  project_vars = can(file("${get_terragrunt_dir()}/project.hcl")) ? read_terragrunt_config("project.hcl") : read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//monitoring_alerts/notification_channel?ref=main"
}

include {
  path = find_in_parent_folders()
}

inputs = {
  type = "pagerduty"
  display_name = "Helix Platform PagerDuty Service for UAT"
  description = "pager duty notification channel."
  project = local.project
  sensitive_labels = {
    service_key = "7fd0beed8aba480bd0ddeeaf8808fbe3"
  } 
}

for amp notification channel:


locals {
  project_vars = can(file("${get_terragrunt_dir()}/project.hcl")) ? read_terragrunt_config("project.hcl") : read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//monitoring_alerts/notification_channel?ref=main"
}

include {
  path = find_in_parent_folders()
}

inputs = {
   type = "webhook_tokenauth"
   display_name = "AMP"
   description = "AMP"
   project = "analytics-poc-admin"
   labels = {
      url      = "https://uatenterpriseapi.equinix.com/v1/gcp/gcpIncidentDetails/saveGcpIncidentData"
   }
}

```
## Resources

| Name | Type |
|------|------|
| [google_monitoring_notification_channel.notification_channel](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/monitoring_notification_channel) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_description"></a> [description](#input\_description) | (Optional) An optional human-readable description of this notification channel. This description may provide additional details, beyond the display name, for the channel. This may not exceed 1024 Unicode characters. | `string` | `"Notification managed by the mineiros-io/terraform-google-monitoring-notification-channel Terraform module."` | no |
| <a name="input_display_name"></a> [display\_name](#input\_display\_name) | (Optional) An optional human-readable name for this notification channel. It is recommended that you specify a non-empty and unique name in order to make it easier to identify the channels in your project, though this is not enforced. The display name is limited to 512 Unicode characters. | `string` | `null` | no |
| <a name="input_enabled"></a> [enabled](#input\_enabled) | (Optional) Whether notifications are forwarded to the described channel. This makes it possible to disable delivery of notifications to a particular channel without removing the channel from all alerting policies that reference the channel. This is a more convenient approach when the change is temporary and you want to receive notifications from the same set of alerting policies on the channel at some point in the future. | `bool` | `true` | no |
| <a name="input_labels"></a> [labels](#input\_labels) | (Optional) Configuration fields that define the channel and its behavior. Labels with sensitive data should be configured via the 'sensitive\_labels' block. | `map(string)` | `{}` | no |
| <a name="input_module_depends_on"></a> [module\_depends\_on](#input\_module\_depends\_on) | (Optional) A list of external resources the module depends on. | `any` | `[]` | no |
| <a name="input_module_enabled"></a> [module\_enabled](#input\_module\_enabled) | (Optional) Whether to create resources within the module or not. | `bool` | `true` | no |
| <a name="input_module_timeouts"></a> [module\_timeouts](#input\_module\_timeouts) | (Optional) How long certain operations (per resource type) are allowed to take before being considered to have failed. | `any` | `{}` | no |
| <a name="input_project"></a> [project](#input\_project) | (Optional) The ID of the project in which the resource belongs. If it is not set, the provider project is used. | `string` | `null` | no |
| <a name="input_sensitive_labels"></a> [sensitive\_labels](#input\_sensitive\_labels) | (Optional) Different notification type behaviors are configured primarily using the the labels field on this resource. This block contains the labels which contain secrets or passwords so that they can be marked sensitive and hidden from plan output. The name of the field, eg: password, will be the key in the labels map in the api request. Credentials may not be specified in both locations and will cause an error. Changing from one location to a different credential configuration in the config will require an apply to update state. | `any` | `null` | no |
| <a name="input_type"></a> [type](#input\_type) | (Required) The type of the notification channel. Valid values are `email`, `slack`, `sms`, `webhook_basicauth` and `pagerduty`. | `string` | n/a | yes |
| <a name="input_user_labels"></a> [user\_labels](#input\_user\_labels) | (Optional) User-supplied key/value data that does not need to conform to the corresponding notification channel schema, unlike the `labels` field. The field can contain up to 64 entries. Each key and value is limited to 63 Unicode characters or 128 bytes, whichever is smaller. Labels and values can contain only lowercase letters, numerals, underscores, and dashes. Keys must begin with a letter. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_module_enabled"></a> [module\_enabled](#output\_module\_enabled) | Whether the module is enabled. |
| <a name="output_notification_channel"></a> [notification\_channel](#output\_notification\_channel) | All attributes of the created `google_monitoring_notification_channel` resource. |
<!-- END_TF_DOCS -->