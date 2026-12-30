terraform {
  required_version = ">= 1.6"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7"
    }
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# --- 2. a map out of a CSV file
locals {
  rows    = csvdecode(file("${path.module}/servers.csv")) # a list of objects, and everything is text
  servers = { for r in local.rows : r.name => merge(r, { port = tonumber(r.port), open = tobool(r.open) }) }
  open    = { for name, s in local.servers : name => s if s.open }
  by_env  = { for name, s in local.servers : s.env => name... } # ... gathers those with the same key in a list
}

output "by_env" {
  value = local.by_env
}

output "ports" {
  value = [for s in local.servers : s.port if s.env == "prod"]
}

# --- 3. a block for each open server
resource "docker_image" "nginx" {
  name         = "nginx:1.30-alpine"
  keep_locally = true
}

resource "docker_container" "gateway" {
  name  = "gateway"
  image = docker_image.nginx.image_id

  dynamic "ports" {
    for_each = { for s in values(local.open) : format("%05d", s.port) => s } # in the order of the ports, as the provider keeps them
    content {
      internal = 80
      external = ports.value.port
      ip       = "127.0.0.1"
    }
  }

  lifecycle {
    # --- 4. asked before (precondition) and after (postcondition)
    precondition {
      condition     = length(local.open) > 0
      error_message = "No server in servers.csv has open = true, so the gateway would serve nobody."
    }
    postcondition {
      condition     = alltrue([for p in self.ports : p.ip == "127.0.0.1"])
      error_message = "The gateway must only listen on 127.0.0.1."
    }
    # --- 5. a new container when the release number changes, and nothing else has to
    replace_triggered_by = [terraform_data.release]
  }
}

variable "release" {
  type    = number
  default = 1
}

resource "terraform_data" "release" {
  input = var.release
}

# a check only warns: the world may be wrong for a moment without stopping your work
check "ports_are_unique" {
  assert {
    condition     = length(distinct([for s in local.servers : s.port])) == length(local.servers)
    error_message = "Two servers in servers.csv have the same port."
  }
}

# --- 6. the same provider twice
provider "aws" {
  region            = "eu-north-1"
  s3_use_path_style = true
}

provider "aws" {
  alias             = "us"
  region            = "us-east-1"
  s3_use_path_style = true
}

module "backup" {
  source = "./regional"
  name   = "course-backup"
  providers = {
    aws.main = aws
    aws.copy = aws.us
  }
}

output "regions" {
  value = module.backup.regions
}
