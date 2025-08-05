/**
 * Copyright 2023 Google LLC
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */
// Define local variables
locals {
  assignees = var.bq_assignees
}

// Create a BigQuery reservation
resource "google_bigquery_reservation" "reservation" {
  name              = var.reservation_id      
  location          = var.location             
  project           = var.project_id           
  slot_capacity     = var.slot_capacity        
  edition           = var.edition            
  ignore_idle_slots = true                     
  concurrency       = 0                      

  // Autoscaling configuration
  autoscale {
    max_slots = 100                            
  }
}

// Assign the reservation to multiple assignees
resource "google_bigquery_assignment" "assignments" {
  for_each    = toset(local.assignees)           
  assignee    = each.value                     
  job_type    = var.job_type                   
  reservation = google_bigquery_reservation.reservation.name        
  location    = var.location                   
}


// Create Slot commitment for the reservation
resource "google_bigquery_reservation_slot_commitment" "slot_commitment" {
  project     = var.project_id
  location    = var.location
  plan        = var.commitment_plan
  slot_count  = var.slot_commitment_count
  edition     = var.edition
}
