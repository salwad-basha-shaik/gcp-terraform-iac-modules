output "folder_id" {
  # value       = google_folder.new_folder.folder_id
  value       = { for folder_name in var.folder_name : folder_name => try(google_folder.folders[folder_name].folder_name, "") }
  description = "ID of the created GCP folder."
}
