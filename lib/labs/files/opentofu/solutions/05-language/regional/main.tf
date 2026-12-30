terraform {
  required_providers {
    aws = {
      source                = "hashicorp/aws"
      version               = ">= 6.0"
      configuration_aliases = [aws.main, aws.copy] # "whoever calls me must give me these two"
    }
  }
}

variable "name" {
  type        = string
  description = "Start of the names of the buckets"
}

resource "aws_s3_bucket" "main" {
  provider = aws.main
  bucket   = "${var.name}-main"
}

resource "aws_s3_bucket" "copy" {
  provider = aws.copy
  bucket   = "${var.name}-copy"
}

output "regions" {
  description = "Where each bucket is"
  value       = { main = aws_s3_bucket.main.region, copy = aws_s3_bucket.copy.region }
}
