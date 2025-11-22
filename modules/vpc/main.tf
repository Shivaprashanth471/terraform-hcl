resource "google_compute_network" "vpc" {
  name                    = "${var.environment}-vpc"
  auto_create_subnetworks = false
  routing_mode           = "REGIONAL"

  depends_on = [google_project_service.compute]
}

resource "google_compute_subnetwork" "public_subnet_zone_a" {
  name          = "${var.environment}-public-subnet-zone-a"
  ip_cidr_range = cidrsubnet(var.vpc_cidr, 4, 0)
  region        = var.region
  network       = google_compute_network.vpc.id

  private_ip_google_access = true
}

resource "google_compute_subnetwork" "public_subnet_zone_b" {
  name          = "${var.environment}-public-subnet-zone-b"
  ip_cidr_range = cidrsubnet(var.vpc_cidr, 4, 1)
  region        = var.region
  network       = google_compute_network.vpc.id

  private_ip_google_access = true
}

resource "google_compute_subnetwork" "private_subnet_zone_a" {
  name          = "${var.environment}-private-subnet-zone-a"
  ip_cidr_range = cidrsubnet(var.vpc_cidr, 4, 2)
  region        = var.region
  network       = google_compute_network.vpc.id

  private_ip_google_access = true

  # Secondary IP ranges for GKE pods and services
  secondary_ip_range {
    range_name    = "pods"
    ip_cidr_range = cidrsubnet(var.vpc_cidr, 6, 8)
  }

  secondary_ip_range {
    range_name    = "services"
    ip_cidr_range = cidrsubnet(var.vpc_cidr, 6, 9)
  }
}

resource "google_compute_subnetwork" "private_subnet_zone_b" {
  name          = "${var.environment}-private-subnet-zone-b"
  ip_cidr_range = cidrsubnet(var.vpc_cidr, 4, 3)
  region        = var.region
  network       = google_compute_network.vpc.id

  private_ip_google_access = true

  # Secondary IP ranges for GKE pods and services
  secondary_ip_range {
    range_name    = "pods"
    ip_cidr_range = cidrsubnet(var.vpc_cidr, 6, 10)
  }

  secondary_ip_range {
    range_name    = "services"
    ip_cidr_range = cidrsubnet(var.vpc_cidr, 6, 11)
  }
}

# Enable required APIs
resource "google_project_service" "compute" {
  project = var.project_id
  service = "compute.googleapis.com"
}

resource "google_project_service" "servicenetworking" {
  project = var.project_id
  service = "servicenetworking.googleapis.com"
}

# Cloud Router for NAT
resource "google_compute_router" "router" {
  count   = var.enable_nat ? 1 : 0
  name    = "${var.environment}-router"
  region  = var.region
  network = google_compute_network.vpc.id

  bgp {
    asn = 64514
  }
}

# NAT Gateway Zone A
resource "google_compute_router_nat" "nat_zone_a" {
  count                              = var.enable_nat ? 1 : 0
  name                               = "${var.environment}-nat-zone-a"
  router                             = google_compute_router.router[0].name
  region                             = var.region
  nat_ip_allocate_option             = "MANUAL_ONLY"
  nat_ips                            = google_compute_address.nat_ip_zone_a[*].self_link
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = google_compute_subnetwork.private_subnet_zone_a.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

# NAT Gateway Zone B
resource "google_compute_router_nat" "nat_zone_b" {
  count                              = var.enable_nat ? 1 : 0
  name                               = "${var.environment}-nat-zone-b"
  router                             = google_compute_router.router[0].name
  region                             = var.region
  nat_ip_allocate_option             = "MANUAL_ONLY"
  nat_ips                            = google_compute_address.nat_ip_zone_b[*].self_link
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = google_compute_subnetwork.private_subnet_zone_b.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

# Static IP addresses for NAT
resource "google_compute_address" "nat_ip_zone_a" {
  count   = var.enable_nat ? 1 : 0
  name    = "${var.environment}-nat-ip-zone-a"
  region  = var.region
}

resource "google_compute_address" "nat_ip_zone_b" {
  count   = var.enable_nat ? 1 : 0
  name    = "${var.environment}-nat-ip-zone-b"
  region  = var.region
}

