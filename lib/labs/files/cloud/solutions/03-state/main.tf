terraform {
  required_version = ">= 1.10"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.9"
    }
  }
  # The state holds the password below in clear text. This encrypts it on disk.
  encryption {
    key_provider "pbkdf2" "mine" {
      passphrase = var.passphrase
    }
    method "aes_gcm" "mine" {
      keys = key_provider.pbkdf2.mine
    }
    state {
      method   = method.aes_gcm.mine
      enforced = true
    }
    plan {
      method   = method.aes_gcm.mine
      enforced = true
    }
  }
}

variable "passphrase" {
  type      = string
  sensitive = true
}

resource "random_password" "db" {
  length = 24
}

resource "docker_network" "app" {
  name = "app"
}

# Made by hand first: docker volume create old-data
import {
  to = docker_volume.data
  id = "old-data"
}

resource "docker_volume" "data" {
  name = "old-data"
}

output "password" {
  value     = random_password.db.result
  sensitive = true
}
