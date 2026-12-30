terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7"
    }
  }
}

variable "name" {
  description = "Name of the site, and of its container"
  type        = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,30}$", var.name))
    error_message = "Use 2-31 small letters, digits and hyphens, and start with a letter."
  }
}

variable "port" {
  description = "Port on this machine"
  type        = number
  validation {
    condition     = var.port >= 1024 && var.port <= 65535
    error_message = "The port must be 1024-65535."
  }
}

variable "text" {
  description = "What the page says"
  type        = string
  default     = "Hello"
}

variable "memory" {
  description = "Memory limit in MB"
  type        = number
  default     = 64
}

resource "docker_image" "nginx" {
  name         = "docker.io/library/nginx:1.30-alpine"
  keep_locally = true
}

resource "docker_container" "this" {
  name   = "site-${var.name}"
  image  = docker_image.nginx.image_id
  memory = var.memory
  # Without this line Docker chooses twice the memory, and every plan wants to change it back
  memory_swap = var.memory * 2
  ports {
    internal = 80
    external = var.port
    ip       = "127.0.0.1"
  }
  upload {
    file    = "/usr/share/nginx/html/index.html"
    content = "<h1>${var.name}: ${var.text}</h1>\n"
  }
}

output "url" {
  description = "Where the site is"
  value       = "http://localhost:${var.port}/"
}
