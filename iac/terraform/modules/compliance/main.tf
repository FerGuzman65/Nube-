# Configuración de AWS Config para evaluación continua
resource "aws_config_configuration_recorder" "labsecure" {
  name     = "labsecure-config-recorder-${var.environment}"
  role_arn = aws_iam_role.config_role.arn

  recording_group {
    all_supported                 = true
    include_global_resource_types = true
  }
}

resource "aws_config_delivery_channel" "labsecure" {
  name           = "labsecure-delivery-channel-${var.environment}"
  s3_bucket_name = var.audit_logs_bucket
  s3_kms_key_arn = var.kms_key_arn
  
  snapshot_delivery_properties {
    delivery_frequency = "Twelve_Hours"
  }
  
  depends_on = [aws_config_configuration_recorder.labsecure]
}

# Configuración de reglas de AWS Config para cumplimiento
resource "aws_config_config_rule" "encrypted_volumes" {
  name        = "encrypted-volumes-${var.environment}"
  description = "Checks if EBS volumes are encrypted"

  source {
    owner             = "AWS"
    source_identifier = "ENCRYPTED_VOLUMES"
  }
}

# Configuración de AWS Security Hub
resource "aws_securityhub_account" "labsecure" {
  enable_default_standards = true
  auto_enable_controls    = true
}

# Habilitar estándares de cumplimiento
resource "aws_securityhub_standards_subscription" "cis" {
  depends_on    = [aws_securityhub_account.labsecure]
  standards_arn = "arn:aws:securityhub:${data.aws_region.current.name}::standards/cis-aws-foundations-benchmark/v/1.2.0"
}

resource "aws_securityhub_standards_subscription" "hipaa" {
  depends_on    = [aws_securityhub_account.labsecure]
  standards_arn = "arn:aws:securityhub:${data.aws_region.current.name}::standards/aws-foundational-security-best-practices/v/1.0.0"
}

# Configuración de AWS GuardDuty
resource "aws_guardduty_detector" "labsecure" {
  enable = true
  
  datasources {
    s3_logs {
      enable = true
    }
    
    kubernetes {
      audit_logs {
        enable = true
      }
    }
    
    malware_protection {
      scan_ec2_instance_with_findings {
        ebs_volumes {
          enable = true
        }
      }
    }
  }
}

data "aws_region" "current" {}

# IAM Role para AWS Config
resource "aws_iam_role" "config_role" {
  name = "LabSecureConfigRole-${var.environment}"
  
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "config.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "config_policy" {
  role       = aws_iam_role.config_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWS_ConfigRole"
}
