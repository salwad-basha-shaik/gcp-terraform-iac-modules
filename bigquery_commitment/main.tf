// Create Slot commitment for the reservation
resource "google_bigquery_capacity_commitment" "slot_commitment" {
  capacity_commitment_id = var.capacity_commitment_id
  project     = var.project_id
  location    = var.location
  plan        = var.commitment_plan
  slot_count  = var.slot_commitment_count
  edition     = var.edition
  renewal_plan = var.renewal_plan
}
