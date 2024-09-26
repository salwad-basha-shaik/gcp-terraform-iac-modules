output "folder_id" {
  # value       = google_folder.new_folder.folder_id
  value       = replace(google_folder.new_folder.folder_id, "folders/", "")
  description = "ID of the created GCP folder."
}
