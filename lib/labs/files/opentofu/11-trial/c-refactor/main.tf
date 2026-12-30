terraform {
  required_version = ">= 1.6"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region            = "eu-north-1"
  s3_use_path_style = true
}

resource "aws_s3_bucket" "sales" {
  bucket = "trial-team-sales"
  tags   = { team = "sales" }
}

resource "aws_iam_role" "sales" {
  name = "trial-team-sales"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "sts:AssumeRole", Principal = { Service = "ec2.amazonaws.com" } }]
  })
}

resource "aws_s3_bucket" "support" {
  bucket = "trial-team-support"
  tags   = { team = "support" }
}

resource "aws_iam_role" "support" {
  name = "trial-team-support"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "sts:AssumeRole", Principal = { Service = "ec2.amazonaws.com" } }]
  })
}
