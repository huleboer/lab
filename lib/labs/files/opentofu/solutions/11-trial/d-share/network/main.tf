terraform {
  required_version = ">= 1.10" # use_lockfile; before that, a table in DynamoDB
  backend "s3" {
    bucket                      = "trial-state"
    key                         = "network.tfstate"
    region                      = "eu-north-1"
    use_lockfile                = true
    use_path_style              = true
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    endpoints                   = { s3 = "http://localhost:4566" }
  }
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "eu-north-1"
}

locals {
  cidr  = "10.60.0.0/16"
  zones = ["eu-north-1a", "eu-north-1b"]
}

resource "aws_vpc" "main" {
  cidr_block = local.cidr
  tags       = { Name = "trial" }
}

resource "aws_subnet" "all" {
  for_each          = { for i, z in local.zones : z => cidrsubnet(local.cidr, 8, i) }
  vpc_id            = aws_vpc.main.id
  availability_zone = each.key
  cidr_block        = each.value
}

output "vpc_id" {
  value = aws_vpc.main.id
}

output "subnet_ids" {
  value = { for z, s in aws_subnet.all : z => s.id }
}
