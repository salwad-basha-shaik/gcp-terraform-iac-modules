###############################################################################
# COMMON MODULE CALL
###############################################################################
module "common_validation" {
  source      = "../common/"
  labels      = var.labels
  platform    = var.platform
  environment = var.environment
}

###############################################################################
# GKE CLUSTER CREATION
# Handles both Standard and Autopilot clusters
###############################################################################

# -----------------------
# Standard Cluster
# -----------------------
# resource "google_container_cluster" "standard" {
#   count    = var.enable_autopilot ? 0 : 1
#   name     = var.cluster_name
#   location = var.region
#   project  = var.project_id
#   network  = var.network
#   subnetwork = var.subnetwork
#   default_max_pods_per_node = var.default_max_pods_per_node

#   # Node pools required for Standard
#   dynamic "node_pool" {
#     for_each = var.node_pools
#     content {
#       name       = node_pool.value.name
#       node_count = node_pool.value.node_count
#       node_config {
#         machine_type = node_pool.value.machine_type
#         preemptible  = lookup(node_pool.value, "preemptible", false)
#         service_account = node_pool.value.service_account
#       }
#       management {
#         auto_upgrade = lookup(node_pool.value, "auto_upgrade", true)
#       }
#     }
#   }

#   # Optional shared configs
#   ip_allocation_policy {
#     cluster_secondary_range_name  = var.cluster_secondary_range_name
#     services_secondary_range_name = var.services_secondary_range_name
#   }

#   private_cluster_config {
#     enable_private_nodes    = var.enable_private_nodes
#     enable_private_endpoint = var.enable_private_endpoint
#     master_ipv4_cidr_block  = var.master_ipv4_cidr_block

#     dynamic "master_global_access_config" {
#       for_each = var.enable_master_global_access != null ? [1] : []
#       content { enabled = var.enable_master_global_access }
#     }
#   }

#   dynamic "master_authorized_networks_config" {
#     for_each = var.enable_authorized_networks ? [1] : []
#     content {
#       gcp_public_cidrs_access_enabled = var.gcp_public_cidrs_access_enabled

#       dynamic "cidr_blocks" {
#         for_each = var.authorized_networks_cidr_blocks
#         content {
#           cidr_block   = cidr_blocks.value.cidr_block
#           display_name = cidr_blocks.value.display_name
#         }
#       }
#     }
#   }

#   release_channel { channel = var.release_channel }
#   # datapath_provider = var.datapath_provider

#   dynamic "gateway_api_config" {
#     for_each = var.enable_gateway_api ? [1] : []
#     content { channel = var.gateway_api_channel }
#   }

#   dynamic "network_policy" {
#     for_each = var.enable_network_policy ? [1] : []
#     content { enabled = var.enable_network_policy }
#   }

#   monitoring_config {
#     enable_components = var.monitoring_components

#     # dynamic "managed_prometheus" {
#     #   for_each = var.enable_managed_prometheus ? [1] : []
#     #   content { enabled = var.enable_managed_prometheus }
#     # }

#     dynamic "advanced_datapath_observability_config" {
#       for_each = var.enable_advanced_datapath_observability ? [1] : []
#       content {
#         enable_metrics = var.advanced_datapath_observability_enable_metrics
#         enable_relay   = var.advanced_datapath_observability_enable_relay
#       }
#     }
#   }

#   logging_config { enable_components = var.logging_components }

#   binary_authorization { evaluation_mode = var.binary_authorization_mode }


#   dynamic "authenticator_groups_config" {
#     for_each = var.enable_google_groups_rbac ? [1] : []
#     content { security_group = var.google_groups_security_group }
#   }

#   dynamic "database_encryption" {
#     for_each = var.enable_database_encryption ? [1] : []
#     content {
#       state    = "ENCRYPTED"
#       key_name = var.database_encryption_key
#     }
#   }

#   dynamic "workload_identity_config" {
#     for_each = var.enable_secret_manager ? [1] : []
#     content { workload_pool = "${var.project_id}.svc.id.goog" }
#   }

#   dynamic "security_posture_config" {
#     for_each = var.enable_security_posture ? [1] : []
#     content {
#       mode               = var.security_posture_mode
#       vulnerability_mode = var.security_posture_vulnerability_mode
#     }
#   }

#   dynamic "maintenance_policy" {
#     for_each = var.enable_maintenance_policy ? [1] : []
#     content {
#       dynamic "recurring_window" {
#         for_each = var.maintenance_recurring_window != null ? [1] : []
#         content {
#           start_time = var.maintenance_recurring_window.start_time
#           end_time   = var.maintenance_recurring_window.end_time
#           recurrence = var.maintenance_recurring_window.recurrence
#         }
#       }
#     }
#   }

#   dynamic "notification_config" {
#     for_each = var.enable_notification_config ? [1] : []
#     content {
#       pubsub {
#         enabled = var.notification_pubsub_enabled
#         topic   = var.notification_pubsub_topic
#       }
#     }
#   }

#   resource_labels = merge(var.labels, var.resource_labels)

#   lifecycle {
#     ignore_changes = [
#       node_pool,
#       initial_node_count,
#     ]
#   }
# }

# -----------------------
# Autopilot Cluster
# -----------------------
resource "google_container_cluster" "autopilot" {
  count    = var.enable_autopilot ? 1 : 0
  name     = var.cluster_name
  location = var.region
  project  = var.project_id
  enable_autopilot = var.enable_autopilot
  network          = var.network
  subnetwork       = var.subnetwork
  networking_mode    = "VPC_NATIVE" 
 # default_max_pods_per_node = var.default_max_pods_per_node
  disable_l4_lb_firewall_reconciliation = var.disable_l4_lb_firewall_reconciliation
  vertical_pod_autoscaling { enabled = true }

  dynamic "secret_manager_config" {
    for_each = var.enable_secret_manager ? [1] : []
    content { enabled = true }
  }

  ip_allocation_policy {
    cluster_secondary_range_name  = var.cluster_secondary_range_name
    services_secondary_range_name = var.services_secondary_range_name
  }

  private_cluster_config {
    enable_private_nodes    = var.enable_private_nodes
    enable_private_endpoint = var.enable_private_endpoint
    master_ipv4_cidr_block  = var.master_ipv4_cidr_block

    dynamic "master_global_access_config" {
      for_each = var.enable_master_global_access != null ? [1] : []
      content { enabled = var.enable_master_global_access }
    }
  }

  dynamic "master_authorized_networks_config" {
    for_each = var.enable_authorized_networks ? [1] : []
    content {
      gcp_public_cidrs_access_enabled = var.gcp_public_cidrs_access_enabled

      dynamic "cidr_blocks" {
        for_each = var.authorized_networks_cidr_blocks
        content {
          cidr_block   = cidr_blocks.value.cidr_block
          display_name = cidr_blocks.value.display_name
        }
      }
    }
  }


  dynamic "node_pool_auto_config" {
    for_each = var.node_pool_auto_config != null ? [var.node_pool_auto_config] : []
    content {
      resource_manager_tags = node_pool_auto_config.value.resource_manager_tags
      dynamic "node_kubelet_config" {
        for_each = node_pool_auto_config.value.node_kubelet_config != null ? [node_pool_auto_config.value.node_kubelet_config] : []
        content {
          insecure_kubelet_readonly_port_enabled = upper(tostring(node_kubelet_config.value.insecure_kubelet_readonly_port_enabled))
        }
      }
      dynamic "network_tags" {
        for_each = node_pool_auto_config.value.network_tags != null ? [node_pool_auto_config.value.network_tags] : []
        content {
          tags = network_tags.value.tags
        }
      }
    }
  }

  release_channel { channel = var.release_channel }
  # datapath_provider = var.datapath_provider

  dynamic "gateway_api_config" {
    for_each = var.enable_gateway_api ? [1] : []
    content { channel = var.gateway_api_channel }
  }

  dynamic "network_policy" {
    for_each = var.enable_network_policy ? [1] : []
    content { enabled = var.enable_network_policy }
  }

  monitoring_config {
    enable_components = var.monitoring_components

    # dynamic "managed_prometheus" {
    #   for_each = var.enable_managed_prometheus ? [1] : []
    #   content { enabled = var.enable_managed_prometheus }
    # }

    # dynamic "advanced_datapath_observability_config" {
    #   for_each = var.enable_advanced_datapath_observability ? [1] : []
    #   content {
    #     enable_metrics = var.advanced_datapath_observability_enable_metrics
    #     enable_relay   = var.advanced_datapath_observability_enable_relay
    #   }
    # }
  }

  logging_config { enable_components = var.logging_components }

  binary_authorization { evaluation_mode = var.binary_authorization_mode }

  dynamic "authenticator_groups_config" {
    for_each = var.enable_google_groups_rbac ? [1] : []
    content { security_group = var.google_groups_security_group }
  }

  dynamic "workload_identity_config" {
    for_each = var.enable_secret_manager ? [1] : []
    content { workload_pool = "${var.project_id}.svc.id.goog" }
  }

  dynamic "cluster_autoscaling" {
    for_each = var.service_account_email != null ? [1] : []
    content {
      auto_provisioning_defaults { service_account = var.service_account_email }
    }
  }

  dynamic "security_posture_config" {
    for_each = var.enable_security_posture ? [1] : []
    content {
      mode               = var.security_posture_mode
      vulnerability_mode = var.security_posture_vulnerability_mode
    }
  }

  dynamic "maintenance_policy" {
    for_each = var.enable_maintenance_policy ? [1] : []
    content {
      dynamic "recurring_window" {
        for_each = var.maintenance_recurring_window != null ? [1] : []
        content {
          start_time = var.maintenance_recurring_window.start_time
          end_time   = var.maintenance_recurring_window.end_time
          recurrence = var.maintenance_recurring_window.recurrence
        }
      }
    }
  }

  dynamic "notification_config" {
    for_each = var.enable_notification_config ? [1] : []
    content {
      pubsub {
        enabled = var.notification_pubsub_enabled
        topic   = var.notification_pubsub_topic
      }
    }
  }

  resource_labels = merge(var.labels, var.resource_labels)
}

###############################################################################
# STATIC IPs
###############################################################################
# resource "google_compute_address" "gateway_ip" {
#   for_each = { for gw in var.gateways : gw.static_ip_name => gw }
#   name     = each.key
#   region   = var.region
#   project  = var.project_id
#   address_type  = "INTERNAL"
#   subnetwork    = var.subnetwork
# }

###############################################################################
# WAIT UNTIL GKE CLUSTER IS READY
###############################################################################
# resource "null_resource" "wait_for_gke_ready" {
#   provisioner "local-exec" {
#     command = <<EOT
#       for i in {1..10}; do
#         STATUS=$(gcloud container clusters describe ${var.cluster_name} \
#           --region ${var.region} \
#           --project ${var.project_id} \
#           --format='value(status)')
#         if [ "$STATUS" = "RUNNING" ]; then
#           echo "GKE cluster is running"
#           exit 0
#         fi
#         echo "GKE not ready yet... retrying in 30s"
#         sleep 30
#       done
#       echo "Cluster did not become ready in time"
#       exit 1
#     EOT
#   }

#   depends_on = [
#     google_container_cluster.standard,
#     google_container_cluster.autopilot
#   ]
# }

###############################################################################
# GET GKE CREDENTIALS
###############################################################################
# resource "null_resource" "get_gke_credentials" {
#   provisioner "local-exec" {
#     command = <<EOT
#       gcloud container clusters get-credentials ${var.cluster_name} \
#         --region ${var.region} --project ${var.project_id}
#     EOT
#   }

#   depends_on = [null_resource.wait_for_gke_ready]
# }

###############################################################################
# CREATE NAMESPACES USING kubectl
###############################################################################
# resource "null_resource" "create_namespaces" {
#   for_each = { for gw in var.gateways : gw.namespace => gw if gw.namespace != "default" }

#   triggers = {
#     cluster_name = var.cluster_name
#     namespace    = each.key
#   }

#   provisioner "local-exec" {
#     command = <<EOT
#       kubectl get namespace ${each.key} >/dev/null 2>&1 || \
#       kubectl create namespace ${each.key}
#     EOT
#   }

#   depends_on = [null_resource.get_gke_credentials]
# }

###############################################################################
# CREATE GATEWAYS USING kubectl
###############################################################################
# resource "null_resource" "create_gateways" {
#   for_each = { for gw in var.gateways : gw.name => gw }

#   triggers = {
#     cluster_name = var.cluster_name
#     gateway_name = each.key
#   }

#   provisioner "local-exec" {
#     command = <<EOT
#       LISTENERS_YAML=$(echo '${jsonencode(each.value.listeners)}' \
#         | jq -r '.[] | "  - name: \(.name)\n    port: \(.port)\n    protocol: \(.protocol)"')

#       cat <<EOF | kubectl apply -f -
# apiVersion: gateway.networking.k8s.io/v1beta1
# kind: Gateway
# metadata:
#   name: ${each.value.name}
#   namespace: ${each.value.namespace}
#   annotations:
#     networking.gke.io/static-ip: ${google_compute_address.gateway_ip[each.value.static_ip_name].address}
# spec:
#   gatewayClassName: ${each.value.gatewayClassName}
#   listeners:
# $LISTENERS_YAML
# EOF
#     EOT
#   }

#   depends_on = [
#     null_resource.create_namespaces,
#     google_compute_address.gateway_ip
#   ]
# }
