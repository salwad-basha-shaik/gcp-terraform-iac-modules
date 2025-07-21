module "test_custom_labels" {
  source = "../"

  project_id             = var.project_id
  location               = var.location
  repository_name        = "test-repo-labels"
  repository_format      = "DOCKER"
  repository_mode        = "STANDARD_REPOSITORY"
  repository_description = "Testing labels input"
  labels = {
    owner       = "test-user"
    environment = "test"
  }
}

output "labels_output" {
  value = module.test_custom_labels.labels
}
