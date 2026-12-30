terraform {
  required_version = ">= 1.6"
  required_providers {
    aws = {
      source  = "hashicorp/awscc" # the ordinary AWS provider, any 6.x
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region            = "eu-north-1"
  s3_use_path_style = true
}

# one bucket for each name
variable "buckets" {
  type    = list(string)
  default = ["trial-in", "trial-out"]
}

variable "queue_password" {
  type      = string
  sensitive = true
  default   = "only-for-the-lab"
}

resource "aws_s3_bucket" "all" {
  for_each = var.buckets
  bucket   = each.key
  tags     = local.tags
}

locals {
  tags = {
    project = "trial"
    where   = local.region
  }
  region = "${local.tags.project}-eu"
}

# the names of all the buckets, as a list
output "names" {
  value = aws_s3_bucket.all[*].bucket
}

# whoever runs this needs it for the next step
output "password" {
  value = var.queue_password
}

resource "aws_ssm_parameter" "count" {
  name  = "/trial/count"
  type  = "String"
  value = "There are " + length(var.buckets) + " buckets"
}
