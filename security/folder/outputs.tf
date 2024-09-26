output "folder_id" {
  value       = google_folder.new_folder.folder_id
  description = "ID of the created GCP folder."
}

output "ids" {
  description = "Folder ids."
  value       = google_folder.new_folder.name
}
