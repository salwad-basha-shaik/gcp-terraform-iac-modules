output "ip_address" {
  value = coalesce(
    try(google_compute_global_address.ip[0].address, null),
    # If no reserved global address, GCLB allocates one after apply; fetch via data or UI.
    null
  )
}
