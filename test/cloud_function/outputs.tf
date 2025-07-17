# Test outputs for Cloud Function module

# HTTP Function with Storage Source
output "http_function_storage_uri" {
  description = "URI of the HTTP function with storage source"
  value       = module.http_function_storage.function_uri
}

output "http_function_storage_name" {
  description = "Name of the HTTP function with storage source"
  value       = module.http_function_storage.function_name
}

# Event Function with Pub/Sub Trigger
output "event_function_pubsub_name" {
  description = "Name of the event function with Pub/Sub trigger"
  value       = module.event_function_pubsub.function_name
}

# Function with Repository Source
output "function_repo_source_uri" {
  description = "URI of the function with repository source"
  value       = module.function_repo_source.function_uri
}

output "function_repo_source_name" {
  description = "Name of the function with repository source"
  value       = module.function_repo_source.function_name
}

# Function with Secrets
output "function_with_secrets_uri" {
  description = "URI of the function with secrets"
  value       = module.function_with_secrets.function_uri
}

output "function_with_secrets_name" {
  description = "Name of the function with secrets"
  value       = module.function_with_secrets.function_name
}

# Summary outputs
output "all_function_names" {
  description = "Names of all test functions"
  value = [
    module.http_function_storage.function_name,
    module.event_function_pubsub.function_name,
    module.function_repo_source.function_name,
    module.function_with_secrets.function_name,
  ]
}

output "http_function_uris" {
  description = "URIs of HTTP functions"
  value = [
    module.http_function_storage.function_uri,
    module.function_repo_source.function_uri,
    module.function_with_secrets.function_uri,
  ]
}
