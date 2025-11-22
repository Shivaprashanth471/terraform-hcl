output "vpc_id" {
  description = "The ID of the VPC"
  value       = module.vpc.vpc_id
}

output "vpc_name" {
  description = "The name of the VPC"
  value       = module.vpc.vpc_name
}

output "public_subnets" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnets
}

output "private_subnets" {
  description = "Private subnet IDs"
  value       = module.vpc.private_subnets
}

output "nat_gateway_ips" {
  description = "NAT Gateway IP addresses"
  value       = module.vpc.nat_gateway_ips
}

output "service_account_email" {
  description = "Service account email"
  value       = module.iam.service_account_email
}

# Kubernetes/GKE Outputs
output "gke_cluster_name" {
  description = "GKE cluster name"
  value       = module.kubernetes.cluster_name
}

output "gke_cluster_endpoint" {
  description = "GKE cluster endpoint"
  value       = module.kubernetes.cluster_endpoint
}

output "gke_cluster_location" {
  description = "GKE cluster location"
  value       = module.kubernetes.cluster_location
}

output "gke_node_service_account" {
  description = "Service account email for GKE nodes"
  value       = module.kubernetes.service_account_email
}

output "gke_cluster_private_endpoint" {
  description = "GKE cluster private endpoint"
  value       = module.kubernetes.cluster_private_endpoint
}

