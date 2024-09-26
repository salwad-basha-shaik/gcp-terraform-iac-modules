output "folder_id" {
  # value       = google_folder.new_folder.folder_id
  value       = regexreplace(google_folder.new_folder.id, "^folders/", "")
  description = "ID of the created GCP folder."
}
