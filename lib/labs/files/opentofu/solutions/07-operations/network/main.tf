terraform {
  required_version = ">= 1.6"
  backend "s3" {} # the rest comes from ../backend.hcl: tofu init -backend-config=../backend.hcl -backend-config=key=network.tfstate
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7"
    }
  }
}

resource "docker_network" "shared" {
  name = "shared-${terraform.workspace}"
}

output "network_name" { # an output is what other states may see
  value = docker_network.shared.name
}
