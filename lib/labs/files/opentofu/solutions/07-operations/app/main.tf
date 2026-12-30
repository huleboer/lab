terraform {
  required_version = ">= 1.6"
  backend "s3" {}
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7"
    }
  }
}

data "terraform_remote_state" "network" {
  backend = "s3"
  config = {
    bucket                      = "tofu-state"
    key                         = "network.tfstate"
    region                      = "eu-north-1"
    use_path_style              = true
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    endpoints                   = { s3 = "http://localhost:4566" }
  }
}

resource "docker_image" "nginx" {
  name         = "nginx:1.30-alpine"
  keep_locally = true
}

resource "docker_container" "app" {
  name  = "app-shared"
  image = docker_image.nginx.image_id
  networks_advanced {
    name = data.terraform_remote_state.network.outputs.network_name
  }
}
