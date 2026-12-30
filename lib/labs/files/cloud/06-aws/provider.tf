terraform {
  required_version = ">= 1.10"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75"
    }
  }
}

variable "target" {
  description = "local: the emulator. real: AWS, with your login and your bill"
  type        = string
  default     = "local"
  validation {
    condition     = contains(["local", "real"], var.target)
    error_message = "The target must be local or real."
  }
}

variable "region" {
  description = "eu-north-1 is Stockholm"
  type        = string
  default     = "eu-north-1"
}

locals {
  emulated = var.target == "local"
  aws      = "http://localhost:4566"
}

provider "aws" {
  region                      = var.region
  access_key                  = local.emulated ? "test" : null
  secret_key                  = local.emulated ? "test" : null
  skip_credentials_validation = local.emulated
  skip_metadata_api_check     = local.emulated
  skip_requesting_account_id  = local.emulated
  s3_use_path_style           = local.emulated

  dynamic "endpoints" {
    for_each = local.emulated ? [local.aws] : []
    content {
      cloudwatch = endpoints.value
      dynamodb   = endpoints.value
      ec2        = endpoints.value
      iam        = endpoints.value
      lambda     = endpoints.value
      logs       = endpoints.value
      s3         = endpoints.value
      sns        = endpoints.value
      sqs        = endpoints.value
      ssm        = endpoints.value
      sts        = endpoints.value
    }
  }

  default_tags {
    tags = {
      course = "cloud"
      owner  = "me"
    }
  }
}
