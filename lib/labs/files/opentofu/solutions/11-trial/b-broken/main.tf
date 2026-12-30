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
  for_each = toset(var.buckets) # a list has no keys
  bucket   = each.key
  tags     = local.tags
}

locals {
  tags = {
    project = "trial"
    where   = local.region
  }
  region = "trial-eu" # the two pointed at each other
}

# the names of all the buckets, as a list
output "names" {
  value = [for b in aws_s3_bucket.all : b.bucket] # [*] is for lists, and for_each gives a map
}

# whoever runs this needs it for the next step
output "password" {
  value     = var.queue_password
  sensitive = true
}

resource "aws_ssm_parameter" "count" {
  name  = "/trial/count"
  type  = "String"
  value = "There are ${length(var.buckets)} buckets"
}
