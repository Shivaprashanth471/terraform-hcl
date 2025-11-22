# GitHub Actions Deployment Guide

This guide explains how to deploy the dev environment using GitHub Actions.

## Prerequisites

Before using GitHub Actions, ensure you have:

1. ✅ GitHub repository with the Terraform code
2. ✅ GCP Service Account with proper permissions
3. ✅ GitHub Secrets configured

## Step 1: Create Service Account for CI/CD

Run these commands locally or in Cloud Shell:

```bash
# Set your project ID
PROJECT_ID="flash-spot-478811-m2"

# Create service account
gcloud iam service-accounts create terraform-cicd \
  --display-name="Terraform CI/CD Service Account" \
  --project=$PROJECT_ID

# Grant necessary permissions
gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:terraform-cicd@$PROJECT_ID.iam.gserviceaccount.com" \
  --role="roles/editor"

gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:terraform-cicd@$PROJECT_ID.iam.gserviceaccount.com" \
  --role="roles/storage.admin"

gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:terraform-cicd@$PROJECT_ID.iam.gserviceaccount.com" \
  --role="roles/iam.serviceAccountAdmin"

gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:terraform-cicd@$PROJECT_ID.iam.gserviceaccount.com" \
  --role="roles/container.admin"

# Create and download key
gcloud iam service-accounts keys create gcp-sa-key.json \
  --iam-account=terraform-cicd@$PROJECT_ID.iam.gserviceaccount.com \
  --project=$PROJECT_ID

# Display the key (copy this)
cat gcp-sa-key.json
```

## Step 2: Configure GitHub Secrets

1. Go to your GitHub repository
2. Navigate to: **Settings** → **Secrets and variables** → **Actions**
3. Click **New repository secret**
4. Add the following secrets:

   | Secret Name | Value | Description |
   |------------|-------|-------------|
   | `GCP_PROJECT_ID` | `flash-spot-478811-m2` | Your GCP project ID |
   | `GCP_SA_KEY` | (paste entire JSON from gcp-sa-key.json) | Service account key JSON |

5. **Important**: Delete the `gcp-sa-key.json` file from your local machine after adding to GitHub:
   ```bash
   rm gcp-sa-key.json
   ```

## Step 3: Set Up GitHub Environment (Optional but Recommended)

For better security and approval workflows:

1. Go to **Settings** → **Environments**
2. Click **New environment**
3. Name it: `dev`
4. (Optional) Add protection rules:
   - Required reviewers
   - Deployment branches

## Step 4: Deploy Using GitHub Actions

### Option 1: Manual Deployment via Workflow Dispatch

1. Go to your GitHub repository
2. Click on **Actions** tab
3. Select **Deploy Dev Environment** workflow
4. Click **Run workflow** button
5. Choose:
   - **Branch**: `main` (or your working branch)
   - **Action**: 
     - `plan` - Only run terraform plan (dry-run)
     - `apply` - Actually deploy infrastructure
6. Click **Run workflow**

### Option 2: Automatic Deployment on Push

The workflow automatically runs when you:
- Push to `main` branch
- Push to `develop` branch
- Make changes to files in `environments/dev/` or `modules/`

This will automatically run `terraform plan` on push, and `terraform apply` when pushing to `main`.

### Option 3: Using Pull Requests

1. Create a pull request to `main` branch
2. The workflow automatically runs `terraform plan` for all changed environments
3. Review the plan output in the PR comments
4. Merge the PR to trigger deployment

## Step 5: Monitor Deployment

### View Workflow Runs

1. Go to **Actions** tab in your repository
2. Click on the latest workflow run
3. Click on the job to see detailed logs
4. Check the **Deployment Summary** at the bottom for infrastructure details

### Check Deployment Status

The workflow will show:
- ✅ Terraform plan/apply status
- ✅ Infrastructure outputs (VPC name, GKE cluster info)
- ✅ Cluster credentials setup
- ⚠️ Any errors or warnings

## Workflow Features

### What the Workflow Does

1. **Format Check**: Validates Terraform code formatting
2. **Validate**: Checks Terraform syntax
3. **Plan**: Shows what will be created/modified
4. **Apply**: Actually creates the infrastructure (when action = apply)
5. **Get Credentials**: Configures kubectl access to GKE cluster
6. **Summary**: Shows deployment summary with infrastructure details

### Workflow Files

- **`.github/workflows/deploy-dev.yml`**: Dedicated workflow for dev environment deployment
- **`.github/workflows/terraform.yml`**: Main CI/CD workflow for all environments (plan only on PRs)

## Troubleshooting

### Error: "Failed to authenticate"

**Solution**: Check that `GCP_SA_KEY` secret is correctly set. The JSON should be the complete content of the service account key file.

### Error: "API not enabled"

**Solution**: The workflow automatically enables APIs, but if you get this error, manually enable:
```bash
gcloud services enable compute.googleapis.com container.googleapis.com --project=flash-spot-478811-m2
```

### Error: "State bucket not found"

**Solution**: The workflow creates the bucket automatically, but if it fails:
```bash
gsutil mb -p flash-spot-478811-m2 -c STANDARD -l asia-south1 gs://terraform-state-flash-spot-478811-m2-dev
gsutil versioning set on gs://terraform-state-flash-spot-478811-m2-dev
```

### Error: "Permission denied"

**Solution**: Ensure the service account has all required roles:
- `roles/editor`
- `roles/storage.admin`
- `roles/iam.serviceAccountAdmin`
- `roles/container.admin`

### Error: "Unable to access cluster"

**If GKE cluster has private endpoint**, you need to:
- Configure authorized networks
- Use a bastion host
- Use Cloud Shell
- Set up VPN

## Post-Deployment

After successful deployment:

1. **Access GKE Cluster**:
   ```bash
   gcloud container clusters get-credentials dev-gke-cluster \
     --region asia-south1-a \
     --project flash-spot-478811-m2
   
   kubectl get nodes
   ```

2. **Verify Infrastructure**:
   ```bash
   # Check VPC
   gcloud compute networks list
   
   # Check GKE cluster
   gcloud container clusters list --region=asia-south1
   
   # Check firewall rules
   gcloud compute firewall-rules list
   ```

3. **Deploy Your First Service**:
   ```bash
   kubectl create deployment hello-world \
     --image=gcr.io/google-samples/hello-app:1.0
   ```

## Security Best Practices

1. ✅ **Never commit service account keys** to the repository
2. ✅ **Use GitHub Secrets** for all sensitive information
3. ✅ **Enable branch protection** on main branch
4. ✅ **Require PR reviews** for production changes
5. ✅ **Use environment protection rules** for production
6. ✅ **Regularly rotate service account keys**
7. ✅ **Use Workload Identity Federation** for production (more secure than service account keys)

## Next Steps

- Deploy your application to the GKE cluster
- Set up CI/CD for your application code
- Configure monitoring and alerting
- Deploy staging and production environments

## Support

If you encounter issues:
1. Check the workflow logs in GitHub Actions
2. Verify all secrets are set correctly
3. Check GCP Console for resource status
4. Review Terraform state: The workflow shows outputs in the summary

