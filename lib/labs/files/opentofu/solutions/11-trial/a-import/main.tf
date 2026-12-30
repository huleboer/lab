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
  region = "eu-north-1"
}

# The ids are different on each machine: ./make.sh writes them, and here they come in as variables.
variable "sg_id" { type = string }
variable "instance_id" { type = string }

import {
  to = aws_security_group.legacy
  id = var.sg_id
}

import {
  to = aws_instance.legacy
  id = var.instance_id
}

resource "aws_security_group" "legacy" {
  name        = "trial-legacy"
  description = "made by hand"
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/8"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

data "aws_instance" "now" {
  instance_id = var.instance_id
}

resource "aws_instance" "legacy" {
  ami                    = data.aws_instance.now.ami
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.legacy.id]
  tags                   = { Name = "trial-legacy", env = "prod" }
}
