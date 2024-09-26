output "folder_id" {
  # value       = google_folder.new_folder.folder_id
  value       = google_folder.new_folder.name
  description = "ID of the created GCP folder."
}
