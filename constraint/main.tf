resource "google_org_policy_custom_constraint" "this" {
  name           = "customConstraints/${var.constraint_name}"
  parent         = var.parent    
  display_name   = var.display_name
  description    = var.description
  resource_types = [var.resource_type]
  method_types   = var.method_types
  condition      = var.condition
  action_type    = var.action_type
}
