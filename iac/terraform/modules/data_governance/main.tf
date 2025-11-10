# Configuración de Macie para descubrimiento de datos sensibles
resource "aws_macie2_account" "labsecure" {
  finding_publishing_frequency = "FIFTEEN_MINUTES"
  status                       = "ENABLED"
}

# Configuración de Amazon Macie Classification Job
resource "aws_macie2_classification_job" "sensitive_data_discovery" {
  job_type = "ONE_TIME"
  name     = "labsecure-sensitive-data-discovery-${var.environment}"
  
  s3_job_definition {
    bucket_definitions {
      account_id = data.aws_caller_identity.current.account_id
      buckets    = ["labsecure-patient-data-${var.environment}"]
    }
  }
  
  depends_on = [aws_macie2_account.labsecure]
}

# Configuración de Amazon Macie Custom Data Identifier
resource "aws_macie2_custom_data_identifier" "hipaa_phi" {
  name                   = "HIPAA-PHI-Identifier-${var.environment}"
  description            = "Identifies potential PHI as defined by HIPAA"
  regex                  = "(?i)(?:\b(SSN|Social Security Number|Patient ID|Medical Record Number|MRN|Date of Birth|DOB|Health Plan Beneficiary Number|Account Number|Medical Record Number|Health Insurance Claim Number|Health Insurance Policy Number|Biometric Identifier|Full Face Photos|Vehicle Identifier|Device Identifier|Web URL|IP Address|Fingerprint|Voiceprint|Photograph|Any other unique identifying number, characteristic, or code)\b)"
  maximum_match_distance = 10
  
  depends_on = [aws_macie2_account.labsecure]
}

# Configuración de AWS Backup para cumplimiento de retención
resource "aws_backup_vault" "labsecure_backup" {
  name        = "labsecure-backup-vault-${var.environment}"
  kms_key_arn = var.kms_key_arn
  
  tags = {
    Name        = "labsecure-backup-vault-${var.environment}"
    Environment = var.environment
    Compliance  = "hipaa,gdpr"
  }
}

resource "aws_backup_plan" "labsecure_backup_plan" {
  name = "labsecure-backup-plan-${var.environment}"

  rule {
    rule_name         = "labsecure-daily-backup-rule"
    target_vault_name = aws_backup_vault.labsecure_backup.name
    schedule          = "cron(0 5 * * ? *)"  # 5 AM UTC daily
    
    lifecycle {
      delete_after = 2555  # 7 años
    }
  }
}
