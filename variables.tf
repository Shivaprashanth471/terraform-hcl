variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "region" {
  description = "The GCP region"
  type        = string
  default     = "asia-south1"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod"
  }
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "enable_nat" {
  description = "Enable NAT gateway for private subnets"
  type        = bool
  default     = true
}

variable "enable_flow_logs" {
  description = "Enable VPC Flow Logs"
  type        = bool
  default     = true
}

# GKE/Kubernetes Variables
variable "enable_gke_private_endpoint" {
  description = "Enable private endpoint for GKE cluster master"
  type        = bool
  default     = true
}

variable "enable_gke_network_policy" {
  description = "Enable Network Policy in GKE cluster"
  type        = bool
  default     = true
}

variable "enable_gke_autoscaling" {
  description = "Enable cluster autoscaling for GKE"
  type        = bool
  default     = true
}

variable "enable_gke_vpa" {
  description = "Enable Vertical Pod Autoscaling for GKE"
  type        = bool
  default     = false
}

variable "gke_release_channel" {
  description = "GKE release channel (RAPID, REGULAR, STABLE)"
  type        = string
  default     = "REGULAR"
}

variable "gke_master_ipv4_cidr_block" {
  description = "CIDR block for GKE master IP range"
  type        = string
  default     = "172.16.0.0/28"
}

variable "gke_node_pool_initial_count" {
  description = "Initial number of nodes in GKE node pool"
  type        = number
  default     = 1
}

variable "gke_node_pool_min_count" {
  description = "Minimum number of nodes in GKE node pool"
  type        = number
  default     = 1
}

variable "gke_node_pool_max_count" {
  description = "Maximum number of nodes in GKE node pool"
  type        = number
  default     = 10
}

variable "gke_node_machine_type" {
  description = "Machine type for GKE nodes"
  type        = string
  default     = "e2-medium"
}

variable "gke_node_preemptible" {
  description = "Use preemptible instances for GKE nodes"
  type        = bool
  default     = true
}

variable "enable_gke_system_node_pool" {
  description = "Enable a separate node pool for system workloads"
  type        = bool
  default     = false
}

