# Enable required APIs
resource "google_project_service" "container" {
  project = var.project_id
  service = "container.googleapis.com"
}

# GKE Service Account for nodes
resource "google_service_account" "gke_node" {
  account_id   = "${var.environment}-gke-node-sa"
  display_name = "${title(var.environment)} GKE Node Service Account"
  project      = var.project_id
}

# Grant required permissions to node service account
resource "google_project_iam_member" "gke_node_logging" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.gke_node.email}"
}

resource "google_project_iam_member" "gke_node_monitoring" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.gke_node.email}"
}

resource "google_project_iam_member" "gke_node_monitoring_viewer" {
  project = var.project_id
  role    = "roles/monitoring.viewer"
  member  = "serviceAccount:${google_service_account.gke_node.email}"
}

resource "google_project_iam_member" "gke_node_artifact_registry" {
  project = var.project_id
  role    = "roles/artifactregistry.reader"
  member  = "serviceAccount:${google_service_account.gke_node.email}"
}

# GKE Cluster
resource "google_container_cluster" "primary" {
  name     = "${var.environment}-gke-cluster"
  location = var.cluster_location

  # Remove default node pool
  remove_default_node_pool = true
  initial_node_count       = 1

  # Network configuration
  network    = var.vpc_name
  subnetwork = var.private_subnet_name

  # Private cluster configuration
  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = var.enable_private_endpoint
    master_ipv4_cidr_block  = var.master_ipv4_cidr_block
  }

  # IP allocation policy
  ip_allocation_policy {
    cluster_secondary_range_name  = var.pods_range_name
    services_secondary_range_name = var.services_range_name
  }

  # Master authorized networks (optional, for private endpoint access)
  dynamic "master_authorized_networks_config" {
    for_each = var.enable_private_endpoint && length(var.master_authorized_networks) > 0 ? [1] : []
    content {
      dynamic "cidr_blocks" {
        for_each = var.master_authorized_networks
        content {
          cidr_block   = cidr_blocks.value.cidr_block
          display_name = cidr_blocks.value.display_name
        }
      }
    }
  }

  # Networking policy
  network_policy {
    enabled = var.enable_network_policy
  }

  # Release channel
  release_channel {
    channel = var.release_channel
  }

  # Cluster autoscaling
  dynamic "cluster_autoscaling" {
    for_each = var.enable_cluster_autoscaling ? [1] : []
    content {
      enabled = true
      resource_limits {
        resource_type = "cpu"
        minimum       = var.autoscaling_min_cpu
        maximum       = var.autoscaling_max_cpu
      }
      resource_limits {
        resource_type = "memory"
        minimum       = var.autoscaling_min_memory
        maximum       = var.autoscaling_max_memory
      }
    }
  }

  # Vertical Pod Autoscaling
  vertical_pod_autoscaling {
    enabled = var.enable_vpa
  }

  # Workload Identity
  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  # Resource Labels
  resource_labels = {
    environment = var.environment
    managed-by  = "terraform"
  }

  # Maintenance window (optional)
  dynamic "maintenance_policy" {
    for_each = var.maintenance_start_time != "" ? [1] : []
    content {
      recurring_window {
        start_time = var.maintenance_start_time
        end_time   = var.maintenance_end_time
        recurrence = var.maintenance_recurrence
      }
    }
  }

  depends_on = [
    google_project_service.container,
  ]
}

# Default node pool
resource "google_container_node_pool" "primary_nodes" {
  name     = "${var.environment}-primary-node-pool"
  location = var.cluster_location
  cluster  = google_container_cluster.primary.name

  node_config {
    preemptible     = var.node_preemptible
    machine_type    = var.node_machine_type
    disk_size_gb    = var.node_disk_size_gb
    disk_type       = var.node_disk_type
    image_type      = var.node_image_type
    service_account = google_service_account.gke_node.email

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]

    # Workload Identity
    workload_metadata_config {
      mode = "GKE_METADATA"
    }

    labels = {
      environment = var.environment
      node-pool   = "primary"
    }

    dynamic "taint" {
      for_each = var.node_preemptible ? [1] : []
      content {
        key    = "node.kubernetes.io/preemptible"
        value  = "true"
        effect = "NO_SCHEDULE"
      }
    }
  }

  autoscaling {
    min_node_count = var.node_pool_min_node_count
    max_node_count = var.node_pool_max_node_count
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }

  depends_on = [google_container_cluster.primary]
}

# Additional node pool for system workloads (optional)
resource "google_container_node_pool" "system_nodes" {
  count    = var.enable_system_node_pool ? 1 : 0
  name     = "${var.environment}-system-node-pool"
  location = var.cluster_location
  cluster  = google_container_cluster.primary.name

  node_config {
    preemptible     = false
    machine_type    = var.system_node_machine_type
    disk_size_gb    = var.system_node_disk_size_gb
    disk_type       = var.system_node_disk_type
    image_type      = var.system_node_image_type
    service_account = google_service_account.gke_node.email

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]

    workload_metadata_config {
      mode = "GKE_METADATA"
    }

    labels = {
      environment = var.environment
      node-pool   = "system"
    }

    taint {
      key    = "node-role.kubernetes.io/system"
      value  = "true"
      effect = "NO_SCHEDULE"
    }
  }

  autoscaling {
    min_node_count = var.system_node_pool_min_node_count
    max_node_count = var.system_node_pool_max_node_count
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }

  depends_on = [google_container_cluster.primary]
}

