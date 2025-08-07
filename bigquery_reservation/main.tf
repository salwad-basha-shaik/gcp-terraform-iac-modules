// Define local variables
locals {
  assignees = var.bq_assignees
}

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

// Create a BigQuery reservation
resource "google_bigquery_reservation" "reservation" {
  name              = var.reservation_id      
  location          = var.location             
  project           = var.project_id           
  slot_capacity     = var.slot_capacity        
  edition           = var.edition            
  ignore_idle_slots = var.ignore_idle_slots                     
  concurrency       = var.concurrency                      

  // Autoscaling configuration
  autoscale {
    max_slots = var.max_slots                            
  }
}

// Assign the reservation to multiple assignees
resource "google_bigquery_reservation_assignment" "assignment" {
  for_each    = toset(local.assignees)            
  assignee    = each.value                     
  job_type    = var.job_type   
  project     = var.project_id                 
  reservation = google_bigquery_reservation.reservation.name        
  location    = var.location                   
}



