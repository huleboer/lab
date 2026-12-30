# Everything in one file, and written three times. Make it a module, without anything being made again.
terraform {
  required_version = ">= 1.6"
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

resource "random_pet" "web" {
  length = 2
}
resource "local_file" "web" {
  filename = "${path.root}/out/web.conf"
  content  = "id=${random_pet.web.id}\nport=8080\n"
}

resource "random_pet" "api" {
  length = 2
}
resource "local_file" "api" {
  filename = "${path.root}/out/api.conf"
  content  = "id=${random_pet.api.id}\nport=8081\n"
}

resource "random_pet" "job" {
  length = 2
}
resource "local_file" "job" {
  filename = "${path.root}/out/job.conf"
  content  = "id=${random_pet.job.id}\nport=8082\n"
}
