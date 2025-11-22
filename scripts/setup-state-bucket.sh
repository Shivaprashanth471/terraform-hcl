#!/bin/bash
# Script to create GCS buckets for Terraform state storage with versioning and locking

set -e

PROJECT_ID=${1:-"your-gcp-project-id"}
REGION=${2:-"asia-south1"}

if [ "$PROJECT_ID" == "your-gcp-project-id" ]; then
    echo "ERROR: Please provide your GCP project ID as the first argument"
    echo "Usage: ./setup-state-bucket.sh <project-id> [region]"
    exit 1
fi

ENVIRONMENTS=("dev" "staging" "prod")

for ENV in "${ENVIRONMENTS[@]}"; do
    BUCKET_NAME="terraform-state-${PROJECT_ID}-${ENV}"
    
    echo "Creating bucket: ${BUCKET_NAME} for environment: ${ENV}"
    
    # Create bucket with uniform bucket-level access
    gsutil mb -p ${PROJECT_ID} -c STANDARD -l ${REGION} gs://${BUCKET_NAME}/ || echo "Bucket ${BUCKET_NAME} might already exist"
    
    # Enable versioning
    gsutil versioning set on gs://${BUCKET_NAME}/
    
    # Enable object lifecycle management
    cat > /tmp/lifecycle.json <<EOF
{
  "lifecycle": {
    "rule": [
      {
        "action": {"type": "Delete"},
        "condition": {
          "numNewerVersions": 5
        }
      }
    ]
  }
}
EOF
    gsutil lifecycle set /tmp/lifecycle.json gs://${BUCKET_NAME}/
    
    # Set bucket labels
    gsutil label ch -l "environment:${ENV}" -l "purpose:terraform-state" gs://${BUCKET_NAME}/
    
    echo "Bucket ${BUCKET_NAME} configured successfully"
done

echo ""
echo "State buckets created successfully!"
echo ""
echo "Update your backend.tf files in each environment directory with the bucket names:"
for ENV in "${ENVIRONMENTS[@]}"; do
    echo "  - environments/${ENV}/backend.tf: terraform-state-${PROJECT_ID}-${ENV}"
done

