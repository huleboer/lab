terraform {
  required_version = ">= 1.10" # use_lockfile; before that, a table in DynamoDB
  backend "s3" {
    bucket                      = "trial-state"
    key                         = "app.tfstate"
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

data "terraform_remote_state" "network" {
  backend = "s3"
  config = {
    bucket                      = "trial-state"
    key                         = "network.tfstate"
    region                      = "eu-north-1"
    use_path_style              = true
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    endpoints                   = { s3 = "http://localhost:4566" }
  }
}

variable "ports" {
  type    = set(number)
  default = [80, 443]
  validation {
    condition     = alltrue([for p in var.ports : p >= 80])
    error_message = "A port must be 80 or higher."
  }
}

resource "aws_security_group" "app" {
  name        = "trial-app"
  description = "trial"
  vpc_id      = data.terraform_remote_state.network.outputs.vpc_id

  dynamic "ingress" {
    for_each = var.ports
    content {
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = ["10.0.0.0/8"]
    }
  }
}

output "subnet_ids" {
  value = data.terraform_remote_state.network.outputs.subnet_ids
}
