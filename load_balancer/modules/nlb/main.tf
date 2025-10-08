#############################################
# Regional Network Load Balancer (L4) Module
# - Supports EXTERNAL and INTERNAL schemes
# - Supports backends via:
#     * Provided instance groups (backend_groups)
#     * Single VM (wrapped into an unmanaged IG)
#############################################

locals {
  is_internal = var.scheme == "INTERNAL"
}

# ------------------------------------------------------------
# Health check (regional)
#   For L4 NLBs, protocol is usually TCP or UDP (UDP uses UDP HC
#   only via gcloud for certain cases; in Terraform, TCP/HTTP are
#   most common). If you choose HTTP HC while serving TCP, the
#   backend service protocol remains TCP.
# ------------------------------------------------------------
resource "google_compute_region_health_check" "hc" {
  name   = "${var.name}-hc"
  region = var.region

  dynamic "tcp_health_check" {
    for_each = var.hc_protocol == "TCP" ? [1] : []
    content { port = var.hc_port }
  }

  dynamic "http_health_check" {
    for_each = var.hc_protocol == "HTTP" ? [1] : []
    content { port = var.hc_port }
  }
}

# ------------------------------------------------------------
# Optional: Single-VM backend (no MIG)
#   We create a ZONAL UNMANAGED instance group containing your VM,
#   then use that group as the backend for the regional backend
#   service. This is the simplest supported way to present a single
#   VM to a backend-service-based NLB.
# ------------------------------------------------------------
resource "google_compute_instance_group" "single_unmanaged" {
  count = var.single_vm_backend.enabled ? 1 : 0

  name = "${var.name}-single-ig"
  zone = var.single_vm_backend.zone

  # Add your VM to this group
  instances = [var.single_vm_backend.instance_self_link]

  # Named port is rarely needed for L4 NLB, but keep it available
  dynamic "named_port" {
    for_each = var.single_vm_backend.named_port == null ? [] : [var.single_vm_backend.named_port]
    content {
      name = named_port.value.name
      port = named_port.value.port
    }
  }
}

# ------------------------------------------------------------
# Backends to attach to the regional backend service
#   - explicit_backends: from caller (instance groups)
#   - single_ig_backends: unmanaged IG created above (if enabled)
# ------------------------------------------------------------
locals {
  explicit_backends = var.backend_groups

  single_ig_backends = var.single_vm_backend.enabled ? [{
    group_self_link = google_compute_instance_group.single_unmanaged[0].self_link
    balancing_mode  = "CONNECTION" # sensible default for L4
  }] : []

  all_backends = concat(local.explicit_backends, local.single_ig_backends)
}

# ------------------------------------------------------------
# Regional Backend Service (L4)
#   Notes:
#   - capacity_scaler is NOT supported for non-managed L4 backends.
#   - protocol must be TCP/UDP for NLB. If you use HTTP health checks,
#     we still set service protocol to TCP (common pattern).
# ------------------------------------------------------------
resource "google_compute_region_backend_service" "default" {
  name                  = "${var.name}-backend"
  region                = var.region
  protocol              = var.hc_protocol == "HTTP" ? "TCP" : var.hc_protocol
  load_balancing_scheme = var.scheme
  health_checks         = [google_compute_region_health_check.hc.id]

  dynamic "backend" {
    for_each = local.all_backends
    content {
      group          = backend.value.group_self_link
      balancing_mode = try(backend.value.balancing_mode, null)
      # capacity_scaler intentionally omitted for L4 NLBs
    }
  }
}

# ------------------------------------------------------------
# Regional Forwarding Rules (one or more frontends)
#   - For EXTERNAL NLB: no network/subnetwork set.
#   - For INTERNAL NLB: must set network + subnetwork (Shared VPC OK).
#   - Optionally use a pre-reserved regional static address via ip_address.
# ------------------------------------------------------------
resource "google_compute_forwarding_rule" "fr" {
  for_each = { for fr in var.forwarding_rules : fr.name => fr }

  name                  = each.value.name
  region                = var.region
  load_balancing_scheme = var.scheme
  ip_protocol           = upper(each.value.protocol)
  backend_service       = google_compute_region_backend_service.default.id

  # Ports
# Ports
  ports     = try(each.value.ports, null)
  all_ports = try(each.value.all_ports, false)


  # Optional pre-reserved IP address (regional)
  ip_address = try(each.value.ip_address, null)

  # INTERNAL scheme requires VPC links (support Shared VPC)
  network    = local.is_internal ? var.shared_vpc_network_self_link    : null
  subnetwork = local.is_internal ? var.shared_vpc_subnetwork_self_link : null
}
