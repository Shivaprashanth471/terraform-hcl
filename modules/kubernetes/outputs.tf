output "cluster_name" {
  description = "GKE cluster name"
  value       = google_container_cluster.primary.name
}

output "cluster_endpoint" {
  description = "GKE cluster endpoint"
  value       = google_container_cluster.primary.endpoint
}

output "cluster_id" {
  description = "GKE cluster ID"
  value       = google_container_cluster.primary.id
}

output "cluster_location" {
  description = "GKE cluster location"
  value       = google_container_cluster.primary.location
}

output "cluster_master_version" {
  description = "GKE cluster master version"
  value       = google_container_cluster.primary.master_version
}

output "cluster_private_endpoint" {
  description = "GKE cluster private endpoint"
  value       = google_container_cluster.primary.private_cluster_config[0].private_endpoint
}

output "cluster_ca_certificate" {
  description = "GKE cluster CA certificate"
  value       = google_container_cluster.primary.master_auth[0].cluster_ca_certificate
  sensitive   = true
}

output "service_account_email" {
  description = "Service account email for GKE nodes"
  value       = google_service_account.gke_node.email
}

output "node_pool_name" {
  description = "Primary node pool name"
  value       = google_container_node_pool.primary_nodes.name
}

output "system_node_pool_name" {
  description = "System node pool name"
  value       = var.enable_system_node_pool ? google_container_node_pool.system_nodes[0].name : null
}

