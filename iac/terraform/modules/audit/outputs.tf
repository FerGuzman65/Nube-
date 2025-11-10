output "audit_logs_bucket" {
  description = "The name of the S3 bucket used for storing audit logs"
  value       = aws_s3_bucket.audit_logs.id
}

output "cloudtrail_arn" {
  description = "The ARN of the CloudTrail trail"
  value       = aws_cloudtrail.labsecure_audit_trail.arn
}

output "cloudwatch_log_group_arn" {
  description = "The ARN of the CloudWatch log group for audit logs"
  value       = aws_cloudwatch_log_group.audit_logs.arn
}
