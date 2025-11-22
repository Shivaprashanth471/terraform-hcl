output "vpc_id" {
  description = "The ID of the VPC"
  value       = google_compute_network.vpc.id
}

output "vpc_name" {
  description = "The name of the VPC"
  value       = google_compute_network.vpc.name
}

output "vpc_self_link" {
  description = "The self link of the VPC"
  value       = google_compute_network.vpc.self_link
}

output "public_subnets" {
  description = "Public subnet information"
  value = {
    zone_a = {
      id         = google_compute_subnetwork.public_subnet_zone_a.id
      name       = google_compute_subnetwork.public_subnet_zone_a.name
      cidr_range = google_compute_subnetwork.public_subnet_zone_a.ip_cidr_range
    }
    zone_b = {
      id         = google_compute_subnetwork.public_subnet_zone_b.id
      name       = google_compute_subnetwork.public_subnet_zone_b.name
      cidr_range = google_compute_subnetwork.public_subnet_zone_b.ip_cidr_range
    }
  }
}

output "private_subnets" {
  description = "Private subnet information"
  value = {
    zone_a = {
      id         = google_compute_subnetwork.private_subnet_zone_a.id
      name       = google_compute_subnetwork.private_subnet_zone_a.name
      cidr_range = google_compute_subnetwork.private_subnet_zone_a.ip_cidr_range
    }
    zone_b = {
      id         = google_compute_subnetwork.private_subnet_zone_b.id
      name       = google_compute_subnetwork.private_subnet_zone_b.name
      cidr_range = google_compute_subnetwork.private_subnet_zone_b.ip_cidr_range
    }
  }
}

output "nat_gateway_ips" {
  description = "NAT Gateway IP addresses"
  value = var.enable_nat ? {
    zone_a = google_compute_address.nat_ip_zone_a[0].address
    zone_b = google_compute_address.nat_ip_zone_b[0].address
  } : {}
}

