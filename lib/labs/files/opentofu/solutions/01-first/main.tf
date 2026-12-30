terraform {
  required_version = ">= 1.10"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.9"
    }
  }
}

provider "docker" {}

resource "local_file" "page" {
  filename = "${path.module}/site/index.html"
  content  = "<h1>Made by OpenTofu</h1>\n"
}

resource "docker_image" "nginx" {
  name         = "docker.io/library/nginx:1.30-alpine"
  keep_locally = true
}

resource "docker_container" "web" {
  name  = "web"
  image = docker_image.nginx.image_id
  ports {
    internal = 80
    external = 8080
    ip       = "127.0.0.1"
  }
  volumes {
    host_path      = abspath("${path.module}/site")
    container_path = "/usr/share/nginx/html"
    read_only      = true
  }
  depends_on = [local_file.page]
}

output "url" {
  value = "http://localhost:${docker_container.web.ports[0].external}/"
}
