# Six things are wrong here. Find them with fmt, validate, tflint, trivy and tofu test, not by reading.
terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "~> 6.75"
    }
  }
}

provider "aws" {
  region = "eu-north-1"
}

variable "enviroment" {
  type = string
  default = "dev"
}

variable "unused" {
  type = string
  default = ""
}

resource "aws_s3_bucket" "logs" {
    bucket = "logs-${var.environment}"
}

resource "aws_security_group" "web" {
  name = "web"
  description = "Web server"
  ingress {
    description = "SSH"
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "web" {
  ami = "ami-12345678"
  instance_type = "t3.mikro"
  vpc_security_group_ids = [aws_security_group.web.id]
}
