# Terraform Multi-Environment GCP Infrastructure

This project provides a comprehensive Terraform setup for provisioning GCP resources across multiple environments (dev, staging, prod) with proper state management and CI/CD integration.

## Project Structure

```
Terraform/
├── modules/
│   ├── vpc/          # VPC with public/private subnets across two zones
│   ├── iam/          # IAM roles and service accounts
│   ├── security/     # Firewall rules and security groups
│   └── kubernetes/   # GKE cluster with node pools
├── environments/
│   ├── dev/          # Development environment configuration
│   ├── staging/      # Staging environment configuration
│   └── prod/         # Production environment configuration
├── scripts/
│   └── setup-state-bucket.sh  # Script to create GCS buckets for state storage
├── .github/
│   └── workflows/
│       └── terraform.yml       # CI/CD pipeline configuration
├── versions.tf       # Terraform version constraints
├── provider.tf       # GCP provider configuration
├── variables.tf      # Root module variables
├── main.tf          # Root module configuration
└── outputs.tf       # Root module outputs
```

## Features

- **Multi-Environment Support**: Separate configurations for dev, staging, and prod
- **VPC with High Availability**: Public and private subnets across two availability zones
- **NAT Gateway**: Configured for private subnet internet access
- **IAM Roles & Service Accounts**: Properly scoped permissions for applications and CI/CD
- **Security Groups**: Firewall rules for secure network access
- **GKE Kubernetes Cluster**: Private GKE cluster with autoscaling and node pools
- **Remote State Storage**: GCS buckets with versioning and state locking
- **CI/CD Pipeline**: Automated Terraform validation, planning, and applying via GitHub Actions

## Prerequisites

1. **GCP Account**: A GCP project with billing enabled
2. **Terraform**: Version >= 1.5.0 installed locally
3. **GCloud CLI**: For running setup scripts
4. **GitHub Repository**: With Actions enabled
5. **GCP Service Account**: For CI/CD authentication (or Workload Identity Federation)

## Setup Instructions

### 1. Initial Setup

```bash
# Clone the repository
git clone <your-repo-url>
cd Terraform

# Make setup script executable
chmod +x scripts/setup-state-bucket.sh
```

### 2. Configure GCP Project

Update the following files with your GCP project ID:

- `environments/dev/terraform.tfvars`
- `environments/staging/terraform.tfvars`
- `environments/prod/terraform.tfvars`
- `environments/dev/backend.tf`
- `environments/staging/backend.tf`
- `environments/prod/backend.tf`

### 3. Create GCS Buckets for State Storage

Run the setup script to create GCS buckets with versioning and lifecycle policies:

```bash
./scripts/setup-state-bucket.sh <your-gcp-project-id> <region>
```

This will create:
- `terraform-state-<project-id>-dev`
- `terraform-state-<project-id>-staging`
- `terraform-state-<project-id>-prod`

### 4. Enable Required GCP APIs

Enable the following APIs in your GCP project:

```bash
gcloud services enable \
  compute.googleapis.com \
  servicenetworking.googleapis.com \
  iam.googleapis.com \
  storage-component.googleapis.com
```

### 5. Configure GitHub Secrets

Add the following secrets to your GitHub repository:

- `GCP_PROJECT_ID`: Your GCP project ID
- `GCP_SA_KEY`: Service account key JSON (for CI/CD)

To create a service account key:

```bash
# Create service account (if not exists)
gcloud iam service-accounts create terraform-cicd \
  --display-name="Terraform CI/CD Service Account"

# Grant necessary permissions
gcloud projects add-iam-policy-binding <project-id> \
  --member="serviceAccount:terraform-cicd@<project-id>.iam.gserviceaccount.com" \
  --role="roles/editor"

gcloud projects add-iam-policy-binding <project-id> \
  --member="serviceAccount:terraform-cicd@<project-id>.iam.gserviceaccount.com" \
  --role="roles/storage.admin"

# Create and download key
gcloud iam service-accounts keys create key.json \
  --iam-account=terraform-cicd@<project-id>.iam.gserviceaccount.com

# Add key.json content to GitHub secret GCP_SA_KEY
```

**Note**: For production, consider using [Workload Identity Federation](https://cloud.google.com/iam/docs/workload-identity-federation) instead of service account keys.

## Usage

### Local Development

For each environment, navigate to its directory and run Terraform commands:

```bash
# Development
cd environments/dev
terraform init
terraform plan
terraform apply

# Staging
cd environments/staging
terraform init
terraform plan
terraform apply

# Production
cd environments/prod
terraform init
terraform plan
terraform apply
```

### CI/CD Pipeline

The GitHub Actions workflow automatically:

1. **On Pull Requests**:
   - Runs `terraform fmt` to check formatting
   - Validates Terraform configuration
   - Runs `terraform plan` for all environments
   - Comments on the PR with plan output

2. **On Merge to Main**:
   - Runs `terraform fmt` and `terraform validate`
   - Runs `terraform plan` and `terraform apply` for all environments

## Infrastructure Components

### VPC Module

Creates:
- VPC network
- 2 public subnets (zone-a, zone-b)
- 2 private subnets (zone-a, zone-b)
- Cloud Router
- NAT Gateway (one per availability zone)
- Static IP addresses for NAT

### IAM Module

Creates:
- Application service account with scoped permissions
- CI/CD service account with Terraform permissions
- IAM bindings for Cloud Run, Storage, and Compute

### Security Module

Creates firewall rules for:
- SSH access (configurable source)
- HTTP/HTTPS traffic
- Internal VPC communication
- Default deny-all ingress (lowest priority)

### Kubernetes/GKE Module

Creates:
- Private GKE cluster with private endpoint
- Primary node pool with autoscaling
- Optional system node pool for system workloads
- Service account for nodes with proper IAM permissions
- Network policy support
- Workload Identity enabled
- Cluster autoscaling and VPA support
- Secondary IP ranges for pods and services

## State Management

Each environment uses its own GCS bucket for state storage with:
- **Versioning**: Enabled for state file history
- **State Locking**: Automatic via GCS backend
- **Lifecycle Policies**: Keeps last 5 versions
- **Workspace Separation**: Each environment has isolated state

## Network Architecture

```
VPC (10.x.0.0/16)
├── Public Subnet Zone A (10.x.0.0/20)
├── Public Subnet Zone B (10.x.1.0/20)
├── Private Subnet Zone A (10.x.2.0/20)
│   ├── NAT Gateway Zone A
│   ├── Pods Secondary Range
│   └── Services Secondary Range
│   └── GKE Cluster (private)
└── Private Subnet Zone B (10.x.3.0/20)
    ├── NAT Gateway Zone B
    ├── Pods Secondary Range
    └── Services Secondary Range
```

## Kubernetes/GKE Configuration

The GKE cluster is deployed in the private subnet with the following features:

- **Private Cluster**: Nodes have no public IP addresses
- **Private Endpoint**: Master endpoint is only accessible from authorized networks
- **Autoscaling**: Both cluster and node pool autoscaling enabled
- **Network Policy**: Enabled for pod-level network isolation
- **Workload Identity**: Enabled for secure access to GCP services
- **Secondary IP Ranges**: Separate ranges for pods and services

## Customization

### Modify CIDR Blocks

Edit `terraform.tfvars` in each environment directory:

```hcl
vpc_cidr = "10.1.0.0/16"  # dev
vpc_cidr = "10.2.0.0/16"  # staging
vpc_cidr = "10.3.0.0/16"  # prod
```

### Adjust Security Rules

Modify `modules/security/main.tf` to customize firewall rules based on your requirements.

### Add Additional Resources

Extend the root `main.tf` to include additional modules or resources as needed.

## Troubleshooting

### State Lock Issues

If you encounter state lock errors:

```bash
# Check lock status
gsutil stat gs://<bucket-name>/<prefix>/terraform.tfstate

# Force unlock (use with caution)
terraform force-unlock <lock-id>
```

### Authentication Issues

Ensure your GCP credentials are configured:

```bash
gcloud auth application-default login
```

Or set the environment variable:

```bash
export GOOGLE_APPLICATION_CREDENTIALS="path/to/service-account-key.json"
```

## Security Best Practices

1. **Never commit** `.tfvars` files with sensitive data
2. **Use GitHub Secrets** for CI/CD authentication
3. **Enable audit logging** for GCS buckets
4. **Rotate service account keys** regularly
5. **Use Workload Identity Federation** for production CI/CD
6. **Restrict IAM permissions** to minimum required

## Contributing

1. Create a feature branch
2. Make your changes
3. Ensure `terraform fmt` and `terraform validate` pass
4. Submit a pull request

The CI/CD pipeline will automatically validate your changes.

## License

[Add your license here]

