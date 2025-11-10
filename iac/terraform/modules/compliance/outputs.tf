output "security_hub_arn" {
  description = "The ARN of the AWS Security Hub"
  value       = aws_securityhub_account.labsecure.arn
}

output "config_recorder_name" {
  description = "The name of the AWS Config recorder"
  value       = aws_config_configuration_recorder.labsecure.name
}

output "guardduty_detector_id" {
  description = "The ID of the GuardDuty detector"
  value       = aws_guardduty_detector.labsecure.id
}
