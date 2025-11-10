resource "aws_cloudtrail" "labsecure_audit_trail" {
  name                          = "labsecure-audit-trail-${var.environment}"
  s3_bucket_name               = aws_s3_bucket.audit_logs.id
  include_global_service_events = true
  is_multi_region_trail        = true
  enable_log_file_validation    = true
  kms_key_id                   = var.kms_key_arn
  
  event_selector {
    read_write_type           = "All"
    include_management_events = true
    
    data_resource {
      type   = "AWS::S3::Object"
      values = ["arn:aws:s3:::"]
    }
  }
}

resource "aws_s3_bucket" "audit_logs" {
  bucket = "labsecure-audit-logs-${var.environment}-${data.aws_caller_identity.current.account_id}"
  
  versioning {
    enabled    = true
    mfa_delete = true
  }
  
  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        kms_master_key_id = var.kms_key_arn
        sse_algorithm     = "aws:kms"
      }
    }
  }
  
  lifecycle_rule {
    enabled = true
    
    noncurrent_version_expiration {
      days = 2555  # 7 años
    }
  }
  
  tags = {
    Name        = "labsecure-audit-logs-${var.environment}"
    Environment = var.environment
    Compliance = "hipaa,gdpr"
  }
}

resource "aws_cloudwatch_log_group" "audit_logs" {
  name              = "/aws/labsecure/audit"
  retention_in_days = 2555  # 7 años
  kms_key_id        = var.kms_key_arn
}

resource "aws_cloudwatch_log_metric_filter" "sensitive_access" {
  name           = "SensitiveDataAccess"
  pattern        = "{ ($.eventName = GetPatientData) || ($.eventName = QueryPatientRecords) }"
  log_group_name = aws_cloudwatch_log_group.audit_logs.name

  metric_transformation {
    name      = "SensitiveDataAccessCount"
    namespace = "LabSecure/Security"
    value     = "1"
  }
}

data "aws_caller_identity" "current" {}
