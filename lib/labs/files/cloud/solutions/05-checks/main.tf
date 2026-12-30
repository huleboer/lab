terraform {
  required_version = ">= 1.10"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75"
    }
  }
}

provider "aws" {
  region = "eu-north-1"
}

variable "environment" {
  description = "dev, test or prod"
  type        = string
  default     = "dev"
  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "The environment must be dev, test or prod."
  }
}

variable "admin_cidr" {
  description = "Where SSH may come from"
  type        = string
  default     = "10.0.0.0/8"
  validation {
    condition     = can(cidrhost(var.admin_cidr, 0)) && !endswith(var.admin_cidr, "/0")
    error_message = "Give a network such as 10.0.0.0/8, and not the whole Internet."
  }
}

resource "aws_s3_bucket" "logs" {
  bucket = "logs-${var.environment}"
}

resource "aws_security_group" "web" {
  name        = "web"
  description = "Web server"
  ingress {
    description = "SSH from the inside"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }
}

resource "aws_instance" "web" {
  ami                    = "ami-12345678"
  instance_type          = var.environment == "prod" ? "t3.small" : "t3.micro"
  vpc_security_group_ids = [aws_security_group.web.id]
  metadata_options {
    http_tokens = "required"
  }
  root_block_device {
    encrypted = true
  }
}
