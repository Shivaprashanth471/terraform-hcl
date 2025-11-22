# Root module configuration
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
  
  backend "gcs" {
    bucket = "terraform-state-flash-spot-478811-m2-staging"
    prefix = "staging/terraform.tfstate"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# Import root module
module "infrastructure" {
  source = "../.."

  project_id       = var.project_id
  region           = var.region
  environment      = var.environment
  vpc_cidr         = var.vpc_cidr
  enable_nat       = var.enable_nat
  enable_flow_logs = var.enable_flow_logs
}

# Local outputs
output "vpc_id" {
  value = module.infrastructure.vpc_id
}

output "vpc_name" {
  value = module.infrastructure.vpc_name
}

output "public_subnets" {
  value = module.infrastructure.public_subnets
}

output "private_subnets" {
  value = module.infrastructure.private_subnets
}

output "nat_gateway_ips" {
  value = module.infrastructure.nat_gateway_ips
}

output "service_account_email" {
  value = module.infrastructure.service_account_email
}

# Kubernetes/GKE Outputs
output "gke_cluster_name" {
  value = module.infrastructure.gke_cluster_name
}

output "gke_cluster_endpoint" {
  value = module.infrastructure.gke_cluster_endpoint
}

output "gke_cluster_location" {
  value = module.infrastructure.gke_cluster_location
}

output "gke_node_service_account" {
  value = module.infrastructure.gke_node_service_account
}

