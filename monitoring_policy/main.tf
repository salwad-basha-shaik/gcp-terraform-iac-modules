# ../monitoring_policy/main.tf

resource "google_monitoring_alert_policy" "alert_policies" {
  for_each = var.monitoring_alert_policies

  project = var.project_id

  display_name  = each.value.display_name
  combiner      = each.value.combiner
  enabled       = each.value.enabled

  # Handle documentation block - it's optional and can be an empty list.
  dynamic "documentation" {
    # Only create the documentation block if documentation content is provided.
    for_each = length(each.value.documentation) > 0 ? each.value.documentation : []

    content {
      content   = documentation.value.content
      mime_type = documentation.value.mime_type
    }
  }

  notification_channels = each.value.notification_channels

  # Dynamically create 'conditions' blocks based on the input variable.
  dynamic "conditions" {
    # Iterate over the 'conditions' list provided to the module.
    # We use `for_each` with an index to allow for multiple conditions if needed.
    for_each = { for idx, cond in each.value.conditions : idx => cond }

    content { # This content block defines the structure for each 'conditions' item.
      display_name = conditions.value.display_name # Directly from the flat condition object in var.monitoring_alert_policies

      # Now, explicitly define the 'condition_threshold' block as required by the resource.
      condition_threshold {
        # Map the flattened attributes from the module's variable to the nested resource arguments.
        comparison      = conditions.value.comparison
        duration        = conditions.value.duration
        filter          = conditions.value.filter_template # 'filter_template' from variable becomes 'filter' for resource
        threshold_value = conditions.value.threshold      # 'threshold' from variable becomes 'threshold_value' for resource

        # Dynamically create 'aggregations' blocks within 'condition_threshold'.
        dynamic "aggregations" {
          for_each = conditions.value.aggregations # Iterate over aggregations for this specific condition.

          content {
            alignment_period   = aggregations.value.alignment_period
            per_series_aligner = aggregations.value.per_series_aligner
            group_by_fields    = aggregations.value.group_by_fields
          }
        }

        # Dynamically create 'trigger' blocks within 'condition_threshold'.
        dynamic "trigger" {
          for_each = conditions.value.trigger # Iterate over triggers for this specific condition.

          content {
            count   = trigger.value.count
            percent = trigger.value.percent
          }
        }
      }
      # If your module supported other condition types (e.g., condition_matched_log),
      # you would define them similarly here, using 'dynamic' blocks if they are lists.
    }
  }

  // REMOVE THIS BLOCK:
  // labels = merge(var.labels, {
  //   environment = var.environment # Assuming your alert policies should also inherit the environment label.
  // })
}