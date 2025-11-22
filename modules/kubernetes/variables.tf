variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "cluster_location" {
  description = "The location (region or zone) of the GKE cluster"
  type        = string
}

variable "vpc_name" {
  description = "The name of the VPC network"
  type        = string
}

variable "private_subnet_name" {
  description = "The name of the private subnet for the GKE cluster"
  type        = string
}

variable "pods_range_name" {
  description = "The name of the secondary range for pods"
  type        = string
  default     = "pods"
}

variable "services_range_name" {
  description = "The name of the secondary range for services"
  type        = string
  default     = "services"
}

variable "enable_private_endpoint" {
  description = "Enable private endpoint for the cluster master"
  type        = bool
  default     = true
}

variable "enable_private_nodes" {
  description = "Enable private nodes in the cluster"
  type        = bool
  default     = true
}

variable "master_ipv4_cidr_block" {
  description = "CIDR block for the cluster master"
  type        = string
  default     = "172.16.0.0/28"
}

variable "master_authorized_networks" {
  description = "List of authorized networks for the master"
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  default = []
}

variable "enable_network_policy" {
  description = "Enable Network Policy in the cluster"
  type        = bool
  default     = true
}

variable "release_channel" {
  description = "The release channel of the cluster"
  type        = string
  default     = "REGULAR"
  validation {
    condition     = contains(["RAPID", "REGULAR", "STABLE", "UNSPECIFIED"], var.release_channel)
    error_message = "Release channel must be one of: RAPID, REGULAR, STABLE, UNSPECIFIED"
  }
}

variable "enable_cluster_autoscaling" {
  description = "Enable cluster autoscaling"
  type        = bool
  default     = true
}

variable "autoscaling_min_cpu" {
  description = "Minimum CPU for cluster autoscaling"
  type        = number
  default     = 2
}

variable "autoscaling_max_cpu" {
  description = "Maximum CPU for cluster autoscaling"
  type        = number
  default     = 100
}

variable "autoscaling_min_memory" {
  description = "Minimum memory (in GB) for cluster autoscaling"
  type        = number
  default     = 4
}

variable "autoscaling_max_memory" {
  description = "Maximum memory (in GB) for cluster autoscaling"
  type        = number
  default     = 1000
}

variable "enable_vpa" {
  description = "Enable Vertical Pod Autoscaling"
  type        = bool
  default     = false
}

variable "enable_binary_authorization" {
  description = "Enable Binary Authorization"
  type        = bool
  default     = false
}

variable "maintenance_start_time" {
  description = "Start time of maintenance window (RFC3339 format)"
  type        = string
  default     = "2024-01-01T03:00:00Z"
}

variable "maintenance_end_time" {
  description = "End time of maintenance window (RFC3339 format)"
  type        = string
  default     = "2024-01-01T05:00:00Z"
}

variable "maintenance_recurrence" {
  description = "Recurrence of maintenance window (RFC5545 format)"
  type        = string
  default     = "FREQ=WEEKLY;BYDAY=SA"
}

# Node Pool Configuration
variable "node_pool_initial_node_count" {
  description = "Initial number of nodes in the primary node pool"
  type        = number
  default     = 1
}

variable "node_pool_min_node_count" {
  description = "Minimum number of nodes in the primary node pool"
  type        = number
  default     = 1
}

variable "node_pool_max_node_count" {
  description = "Maximum number of nodes in the primary node pool"
  type        = number
  default     = 10
}

variable "node_preemptible" {
  description = "Use preemptible instances for nodes"
  type        = bool
  default     = true
}

variable "node_machine_type" {
  description = "Machine type for nodes"
  type        = string
  default     = "e2-medium"
}

variable "node_disk_size_gb" {
  description = "Disk size in GB for nodes"
  type        = number
  default     = 50
}

variable "node_disk_type" {
  description = "Disk type for nodes"
  type        = string
  default     = "pd-standard"
}

variable "node_image_type" {
  description = "Image type for nodes"
  type        = string
  default     = "COS_CONTAINERD"
}

# System Node Pool Configuration
variable "enable_system_node_pool" {
  description = "Enable a separate node pool for system workloads"
  type        = bool
  default     = false
}

variable "system_node_pool_initial_node_count" {
  description = "Initial number of nodes in the system node pool"
  type        = number
  default     = 2
}

variable "system_node_pool_min_node_count" {
  description = "Minimum number of nodes in the system node pool"
  type        = number
  default     = 2
}

variable "system_node_pool_max_node_count" {
  description = "Maximum number of nodes in the system node pool"
  type        = number
  default     = 5
}

variable "system_node_machine_type" {
  description = "Machine type for system nodes"
  type        = string
  default     = "e2-standard-2"
}

variable "system_node_disk_size_gb" {
  description = "Disk size in GB for system nodes"
  type        = number
  default     = 50
}

variable "system_node_disk_type" {
  description = "Disk type for system nodes"
  type        = string
  default     = "pd-standard"
}

variable "system_node_image_type" {
  description = "Image type for system nodes"
  type        = string
  default     = "COS_CONTAINERD"
}

