output "folder_id" {
  # value       = google_folder.new_folder.folder_id
  value       = split("/", google_folder.new_folder.id)[1]
  description = "ID of the created GCP folder."
}
