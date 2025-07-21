check "repository_name_output" {
  assert {
    condition     = module.test_repo.repository_name == "test-artifact-registry"
    error_message = "Expected repository name output to be 'test-artifact-registry'"
  }
}

check "repository_name_not_empty" {
  assert {
    condition     = length(module.test_repo.repository_name) > 0
    error_message = "Repository name output should not be empty"
  }
}
