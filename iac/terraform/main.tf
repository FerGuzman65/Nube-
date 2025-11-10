terraform {
  required_version = ">= 1.0.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.0"
    }
  }
  
  backend "s3" {
    # Will be configured during CI/CD setup
  }
}

provider "aws" {
  region = var.aws_region
  
  default_tags {
    tags = {
      Environment = var.environment
      Project     = "LabSecure"
      ManagedBy   = "Terraform"
      Compliance  = "HIPAA/GDPR"
    }
  }
}

# Core modules
module "networking" {
  source = "./modules/network"
  
  environment = var.environment
  vpc_cidr    = var.vpc_cidr
  azs         = var.azs
}

module "security" {
  source = "./modules/security"
  
  vpc_id      = module.networking.vpc_id
  environment = var.environment
}

module "storage" {
  source = "./modules/storage"
  
  environment = var.environment
  kms_key_arn = module.security.kms_key_arn
  db_username = var.db_username
  db_password = var.db_password
  vpc_id      = module.networking.vpc_id
  private_subnet_ids = module.networking.private_subnet_ids
}

module "monitoring" {
  source = "./modules/monitoring"
  
  environment = var.environment
  vpc_id      = module.networking.vpc_id
  kms_key_arn = module.security.kms_key_arn
}

module "access_control" {
  source = "./modules/access_control"
  
  environment = var.environment
  vpc_id      = module.networking.vpc_id
  kms_key_arn = module.security.kms_key_arn
  public_subnet_ids = module.networking.public_subnet_ids
}

# Outputs
output "vpc_id" {
  value = module.networking.vpc_id
}

output "rds_endpoint" {
  value     = module.storage.rds_endpoint
  sensitive = true
}

output "api_gateway_url" {
  value = module.access_control.api_gateway_url
}

output "cloudtrail_log_bucket" {
  value = module.monitoring.cloudtrail_log_bucket
}

output "kms_key_arn" {
  value     = module.security.kms_key_arn
  sensitive = true
}

output "security_hub_arn" {
  value = module.monitoring.security_hub_arn
}
