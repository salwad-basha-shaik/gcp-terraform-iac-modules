resource "google_artifact_registry_repository" "artifact" {
  repository_id           = var.repository_name
  location                = var.location
  format                  = var.repository_format
  mode                    = var.repository_mode
  description             = var.repository_description
  kms_key_name            = var.kms_key_name
  labels     = merge(var.labels, { created_by = "iac_tool_ran_by_ccoe_team" })
  docker_config {
    immutable_tags = var.repository_format == "DOCKER" ? var.immutable_tags : null

}
}
