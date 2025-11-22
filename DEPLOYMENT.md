# Deployment Guide

This guide walks you through deploying your Terraform infrastructure step by step.

## Prerequisites Check

Before deploying, ensure you have:
- ✅ Terraform installed (>= 1.5.0)
- ✅ GCloud CLI installed and authenticated
- ✅ Access to GCP project: `flash-spot-478811-m2`
- ✅ Sufficient permissions (Owner or Editor role)

Verify authentication:
```bash
gcloud auth list
gcloud config set project flash-spot-478811-m2
```

## Step 1: Create GCS Buckets for State Storage

Create the state storage buckets for all environments:

```bash
# Make script executable (if not already)
chmod +x scripts/setup-state-bucket.sh

# Run the setup script
./scripts/setup-state-bucket.sh flash-spot-478811-m2 asia-south1
```

This creates:
- `terraform-state-flash-spot-478811-m2-dev`
- `terraform-state-flash-spot-478811-m2-staging`
- `terraform-state-flash-spot-478811-m2-prod`

## Step 2: Enable Required GCP APIs

Enable all necessary APIs for your infrastructure:

```bash
gcloud services enable \
  compute.googleapis.com \
  container.googleapis.com \
  servicenetworking.googleapis.com \
  iam.googleapis.com \
  storage-component.googleapis.com \
  logging.googleapis.com \
  monitoring.googleapis.com \
  artifactregistry.googleapis.com \
  --project=flash-spot-478811-m2
```

## Step 3: Deploy Development Environment

Start with the development environment:

```bash
# Navigate to dev environment
cd environments/dev

# Initialize Terraform (this will configure the GCS backend)
terraform init

# Review the execution plan
terraform plan

# Apply the infrastructure (this will take 10-15 minutes)
terraform apply
```

**What will be created:**
- VPC network with public and private subnets (2 zones)
- NAT gateways for private subnets
- Firewall rules
- IAM service accounts
- GKE cluster with node pools
- All necessary networking components

## Step 4: Configure kubectl Access

Once the GKE cluster is created, configure kubectl:

```bash
# Get cluster credentials
gcloud container clusters get-credentials dev-gke-cluster \
  --region asia-south1-a \
  --project flash-spot-478811-m2

# Verify cluster access
kubectl get nodes
kubectl get pods --all-namespaces
```

If the cluster uses a private endpoint, you may need to set up access:
```bash
# For private clusters, configure authorized networks
# Or use a bastion host/VPN for access
```

## Step 5: Deploy Staging Environment (Optional)

Once dev is working, deploy staging:

```bash
cd ../staging
terraform init
terraform plan
terraform apply
```

## Step 6: Deploy Production Environment (Optional)

For production, be extra careful:

```bash
cd ../prod
terraform init
terraform plan  # Review carefully!
terraform apply  # Only after thorough review
```

## Step 7: Set Up GitHub Actions CI/CD

### Create Service Account for CI/CD

```bash
# Create service account
gcloud iam service-accounts create terraform-cicd \
  --display-name="Terraform CI/CD Service Account" \
  --project=flash-spot-478811-m2

# Grant necessary permissions
gcloud projects add-iam-policy-binding flash-spot-478811-m2 \
  --member="serviceAccount:terraform-cicd@flash-spot-478811-m2.iam.gserviceaccount.com" \
  --role="roles/editor"

gcloud projects add-iam-policy-binding flash-spot-478811-m2 \
  --member="serviceAccount:terraform-cicd@flash-spot-478811-m2.iam.gserviceaccount.com" \
  --role="roles/storage.admin"

gcloud projects add-iam-policy-binding flash-spot-478811-m2 \
  --member="serviceAccount:terraform-cicd@flash-spot-478811-m2.iam.gserviceaccount.com" \
  --role="roles/iam.serviceAccountAdmin"

# Create and download key
gcloud iam service-accounts keys create gcp-sa-key.json \
  --iam-account=terraform-cicd@flash-spot-478811-m2.iam.gserviceaccount.com \
  --project=flash-spot-478811-m2

# Copy the key content
cat gcp-sa-key.json
```

### Add GitHub Secrets

1. Go to your GitHub repository
2. Navigate to: **Settings** → **Secrets and variables** → **Actions**
3. Add the following secrets:

   - **GCP_PROJECT_ID**: `flash-spot-478811-m2`
   - **GCP_SA_KEY**: Paste the entire content of `gcp-sa-key.json`

4. **Security Note**: Delete `gcp-sa-key.json` after adding to GitHub:
   ```bash
   rm gcp-sa-key.json
   ```

## Step 8: Verify Infrastructure

### Check VPC and Networking

```bash
# List VPCs
gcloud compute networks list

# List subnets
gcloud compute networks subnets list

# Check firewall rules
gcloud compute firewall-rules list
```

### Check GKE Cluster

```bash
# List clusters
gcloud container clusters list --region=asia-south1

# Get cluster details
gcloud container clusters describe dev-gke-cluster \
  --region=asia-south1-a \
  --project=flash-spot-478811-m2
```

### Check Service Accounts

```bash
# List service accounts
gcloud iam service-accounts list --project=flash-spot-478811-m2
```

## Step 9: Deploy Your First Kubernetes Service

Test your cluster by deploying a sample application:

```bash
# Create a simple deployment
kubectl create deployment hello-world \
  --image=gcr.io/google-samples/hello-app:1.0

# Expose as a service
kubectl expose deployment hello-world \
  --type=LoadBalancer \
  --port=8080

# Check status
kubectl get services
kubectl get pods
```

## Troubleshooting

### Terraform State Lock Issues

If you get state lock errors:
```bash
# Check lock status
gsutil stat gs://terraform-state-flash-spot-478811-m2-dev/dev/terraform.tfstate

# If needed, force unlock (use with caution!)
terraform force-unlock <LOCK_ID>
```

### GKE Cluster Access Issues

If you can't access a private GKE cluster:
```bash
# Check if you're authorized
gcloud container clusters get-credentials dev-gke-cluster \
  --region asia-south1-a

# For private clusters, ensure your IP is in authorized networks
# Or use Cloud Shell for access
```

### API Not Enabled Errors

If you get API not enabled errors:
```bash
# Enable the specific API
gcloud services enable <API_NAME> --project=flash-spot-478811-m2
```

## Next Steps

1. **Configure Ingress**: Set up an ingress controller for your services
2. **Set up Monitoring**: Configure Cloud Monitoring and Logging
3. **Create Namespaces**: Organize your Kubernetes resources
4. **Deploy Applications**: Start deploying your microservices
5. **Set up CI/CD for Apps**: Configure deployment pipelines for your applications

## Useful Commands

### Terraform Commands
```bash
# Format code
terraform fmt -recursive

# Validate configuration
terraform validate

# Show current state
terraform show

# List outputs
terraform output
```

### GKE Commands
```bash
# Get cluster credentials
gcloud container clusters get-credentials <cluster-name> \
  --region <region> \
  --project flash-spot-478811-m2

# Scale node pool
gcloud container clusters resize <cluster-name> \
  --num-nodes=3 \
  --node-pool=<pool-name> \
  --region <region>
```

### GCS Bucket Commands
```bash
# List state buckets
gsutil ls | grep terraform-state

# Check bucket contents
gsutil ls gs://terraform-state-flash-spot-478811-m2-dev/
```

## Support

For issues or questions:
1. Check Terraform output for error messages
2. Review GCP Console for resource status
3. Check Terraform state: `terraform show`
4. Verify IAM permissions if getting access errors

