resource "google_folder" "new_folder" {
  display_name = var.folder_name
  parent       = "${var.parent_type}/${var.parent_folder_id}"
}

resource "google_folder_iam_binding" "folder_binding" {
 folder   = google_folder.new_folder.name
 for_each = var.role_bindings
 role    = each.value.role_name
 members = each.value.members
}