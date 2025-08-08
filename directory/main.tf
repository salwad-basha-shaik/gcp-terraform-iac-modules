resource "google_folder" "new_folder" {
  display_name = var.folder_name
  parent       = "${var.parent_type}/${var.parent_folder_id}"
}