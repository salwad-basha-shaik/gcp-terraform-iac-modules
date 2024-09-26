output "folder_id" {
  # value       = google_folder.new_folder.folder_id
  value       = google_folder.new_folder.id
  description = "ID of the created GCP folder."
}
