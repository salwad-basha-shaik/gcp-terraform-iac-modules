<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 0.13.0 |
| <a name="requirement_google"></a> [google](#requirement\_google) | >= 5.13.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | >= 5.13.0 |

## Example

```hcl

locals {
  project_vars = can(file("${get_terragrunt_dir()}/project.hcl")) ? read_terragrunt_config("project.hcl") : read_terragrunt_config(find_in_parent_folders("project.hcl"))
  project          = local.project_vars.locals.project_id
}

terraform {
  source = "git::https://${get_env("GITHUB_USER", "")}:${get_env("GITHUB_TOKEN", "")}@github.com/equinix-enterpriseapps/eqx-gcp-iac-modules.git//monitoring_alerts?ref=main"
}

include {
  path = find_in_parent_folders()
}

inputs = {
  project                        = local.project
  policies                       = [jsondecode(file("alerts.json"))]
  fallback_notification_channels = ["#fallback-channel", "projects/analytics-poc-admin/notificationChannels/8378664934024116658"]
  notification_channel_ids = {
    "#fallback-channel" : "projects/analytics-poc-admin/notificationChannels/8378664934024116658",
    "#notification_channel" : "projects/analytics-poc-admin/notificationChannels/8378664934024116658"
  }
  default_user_labels = {
    #cc = "all-alerts-will-have-this-label"
  } 
}


```
## Resources

| Name | Type |
|------|------|
| [google_monitoring_alert_policy.alert_policy](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/monitoring_alert_policy) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_default_user_labels"></a> [default\_user\_labels](#input\_default\_user\_labels) | User labels to be set for __all__ alerts | `map(any)` | `{}` | no |
| <a name="input_fallback_notification_channels"></a> [fallback\_notification\_channels](#input\_fallback\_notification\_channels) | List of 'display names' or 'id' for NCs to be set for all alerts that don't provide 'notificaiton\_channels' | `list(any)` | `[]` | no |
| <a name="input_notification_channel_ids"></a> [notification\_channel\_ids](#input\_notification\_channel\_ids) | Enables you to provide the the NCs 'display name' instead of 'id', { nc\_display\_name: nc\_id  } or output from tf-module-gcp-notification-channels | `map(string)` | `{}` | no |
| <a name="input_policies"></a> [policies](#input\_policies) | List of the actual alert configs | `any` | n/a | yes |
| <a name="input_project"></a> [project](#input\_project) | Project ID to create the alerts in | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_alert_ids"></a> [alert\_ids](#output\_alert\_ids) | The id of the alerts |
<!-- END_TF_DOCS -->