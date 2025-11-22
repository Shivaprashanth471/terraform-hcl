# Service Account for Applications
resource "google_service_account" "app_service_account" {
  account_id   = "${var.environment}-app-sa"
  display_name = "${title(var.environment)} Environment Application Service Account"
  project      = var.project_id
}

# IAM Role: Application Runner
resource "google_project_iam_member" "app_runner" {
  project = var.project_id
  role    = "roles/run.invoker"
  member  = "serviceAccount:${google_service_account.app_service_account.email}"
}

# IAM Role: Cloud Storage Access
resource "google_project_iam_member" "storage_access" {
  project = var.project_id
  role    = "roles/storage.objectViewer"
  member  = "serviceAccount:${google_service_account.app_service_account.email}"
}

# IAM Role: Compute Instance Access (for private instances)
resource "google_project_iam_member" "compute_access" {
  project = var.project_id
  role    = "roles/compute.instanceAdmin.v1"
  member  = "serviceAccount:${google_service_account.app_service_account.email}"
}

# Service Account for CI/CD
resource "google_service_account" "cicd_service_account" {
  account_id   = "${var.environment}-cicd-sa"
  display_name = "${title(var.environment)} Environment CI/CD Service Account"
  project      = var.project_id
}

# IAM Role: Terraform State Access
resource "google_project_iam_member" "terraform_state_admin" {
  project = var.project_id
  role    = "roles/storage.admin"
  member  = "serviceAccount:${google_service_account.cicd_service_account.email}"
}

# IAM Role: Terraform Apply Permissions
resource "google_project_iam_member" "terraform_editor" {
  project = var.project_id
  role    = "roles/editor"
  member  = "serviceAccount:${google_service_account.cicd_service_account.email}"
}

# Service Account Keys (for CI/CD - use Workload Identity Federation in production)
resource "google_service_account_key" "cicd_key" {
  service_account_id = google_service_account.cicd_service_account.name
  public_key_type    = "TYPE_X509_PEM_FILE"
}

