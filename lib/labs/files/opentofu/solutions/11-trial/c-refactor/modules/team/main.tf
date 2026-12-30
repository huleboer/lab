terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
  }
}

variable "name" {
  type        = string
  description = "Name of the team"
}

resource "aws_s3_bucket" "this" {
  bucket = "trial-team-${var.name}"
  tags   = { team = var.name }
}

resource "aws_iam_role" "this" {
  name = "trial-team-${var.name}"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "sts:AssumeRole", Principal = { Service = "ec2.amazonaws.com" } }]
  })
}
