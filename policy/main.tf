
resource "google_org_policy_policy" "policy" {
  name   = "${var.policy_scope}/${var.scope_id}/policies/${var.constraint}"
  parent = "${var.policy_scope}/${var.scope_id}"

  spec {
    inherit_from_parent  = var.inherit_from_parent
    reset                = var.reset
    rules {
      values {
        allowed_values = var.allowed_values
        denied_values  = var.denied_values
      }
      enforce    = var.enforce
      allow_all  = var.allow_all
      deny_all   = var.deny_all
    }
    
    
  }
}
