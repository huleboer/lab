# Valid, and against three of the company's rules. The policy finds them in the plan.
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

resource "aws_s3_bucket" "logs" {
  bucket = "course-logs"
}

resource "aws_s3_bucket" "data" {
  bucket = "course-data"
  tags   = { owner = "data" }
}

resource "aws_instance" "app" {
  ami           = "ami-12345678"
  instance_type = "m7i.24xlarge"
  tags          = { owner = "web" }
}

resource "aws_security_group" "app" {
  name = "course-policy"
  tags = { owner = "web" }
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
