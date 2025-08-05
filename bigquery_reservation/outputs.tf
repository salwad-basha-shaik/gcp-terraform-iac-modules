output "assignment_ids" {
  value = [for a in google_bigquery_assignment.assignments : a.id]
}

output "reservation_id" {
  value = google_bigquery_reservation.shared_reservation.id
}