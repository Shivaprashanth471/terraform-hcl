output "service_account_email" {
  description = "Application Service Account email"
  value       = google_service_account.app_service_account.email
}

output "cicd_service_account_email" {
  description = "CI/CD Service Account email"
  value       = google_service_account.cicd_service_account.email
}

output "cicd_service_account_key" {
  description = "CI/CD Service Account key (base64 encoded)"
  value       = google_service_account_key.cicd_key.private_key
  sensitive   = true
}

