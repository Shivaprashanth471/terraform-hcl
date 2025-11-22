# VPC Module
module "vpc" {
  source = "./modules/vpc"

  project_id        = var.project_id
  region            = var.region
  environment       = var.environment
  vpc_cidr          = var.vpc_cidr
  enable_nat        = var.enable_nat
  enable_flow_logs  = var.enable_flow_logs
}

# IAM Module
module "iam" {
  source = "./modules/iam"

  project_id  = var.project_id
  environment = var.environment
}

# Security Groups (Firewall Rules) Module
module "security" {
  source = "./modules/security"

  project_id          = var.project_id
  environment         = var.environment
  vpc_name            = module.vpc.vpc_name
  allowed_source_cidr = var.environment == "prod" ? "0.0.0.0/0" : "10.0.0.0/8"
  internal_cidr_range = var.vpc_cidr
}

# Kubernetes/GKE Module
module "kubernetes" {
  source = "./modules/kubernetes"

  project_id          = var.project_id
  environment         = var.environment
  cluster_location    = "${var.region}-a"
  vpc_name            = module.vpc.vpc_name
  private_subnet_name = module.vpc.private_subnets.zone_a.name
  pods_range_name     = "pods"
  services_range_name = "services"

  # GKE Configuration
  enable_private_endpoint       = var.enable_gke_private_endpoint
  enable_network_policy         = var.enable_gke_network_policy
  enable_cluster_autoscaling    = var.enable_gke_autoscaling
  enable_vpa                    = var.enable_gke_vpa
  release_channel               = var.gke_release_channel
  master_ipv4_cidr_block        = var.gke_master_ipv4_cidr_block

  # Node Pool Configuration
  node_pool_initial_node_count = var.gke_node_pool_initial_count
  node_pool_min_node_count     = var.gke_node_pool_min_count
  node_pool_max_node_count     = var.gke_node_pool_max_count
  node_machine_type            = var.gke_node_machine_type
  node_preemptible             = var.gke_node_preemptible

  # System Node Pool (optional)
  enable_system_node_pool = var.enable_gke_system_node_pool
}

