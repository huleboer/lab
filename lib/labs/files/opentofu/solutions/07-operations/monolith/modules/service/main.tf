terraform {
  required_providers {
    random = {
      source = "hashicorp/random"
    }
    local = {
      source = "hashicorp/local"
    }
  }
}

variable "name" {
  type        = string
  description = "Name of the service, and of its file"
}

variable "port" {
  type        = number
  description = "The port it listens on"
}

resource "random_pet" "this" {
  length = 2
}

resource "local_file" "this" {
  filename = "${path.root}/out/${var.name}.conf"
  content  = "id=${random_pet.this.id}\nport=${var.port}\n"
}

output "id" {
  description = "The service's id"
  value       = random_pet.this.id
}
