# Set CLOUDSTACK_API_URL, CLOUDSTACK_API_KEY and CLOUDSTACK_SECRET_KEY: module 5 says how to make a key
terraform {
  required_version = ">= 1.10"
  required_providers {
    cloudstack = {
      source  = "cloudstack/cloudstack"
      version = "~> 0.7"
    }
  }
}

provider "cloudstack" {}
