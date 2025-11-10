output "backup_vault_arn" {
  description = "The ARN of the backup vault"
  value       = aws_backup_vault.labsecure_backup.arn
}

output "macie_account_status" {
  description = "The status of the Amazon Macie account"
  value       = aws_macie2_account.labsecure.status
}

output "classification_job_id" {
  description = "The ID of the Macie classification job"
  value       = aws_macie2_classification_job.sensitive_data_discovery.id
}
