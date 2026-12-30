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

variable "teams" {
  type    = set(string)
  default = ["sales", "support", "ops"] # ops came last, after a plan with nothing to do
}

module "team" {
  source   = "./modules/team"
  for_each = var.teams
  name     = each.key
}

moved {
  from = aws_s3_bucket.sales
  to   = module.team["sales"].aws_s3_bucket.this
}
moved {
  from = aws_iam_role.sales
  to   = module.team["sales"].aws_iam_role.this
}
moved {
  from = aws_s3_bucket.support
  to   = module.team["support"].aws_s3_bucket.this
}
moved {
  from = aws_iam_role.support
  to   = module.team["support"].aws_iam_role.this
}
