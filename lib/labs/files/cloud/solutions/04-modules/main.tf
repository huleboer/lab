terraform {
  required_version = ">= 1.10"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7"
    }
  }
}

variable "sites" {
  description = "The sites to run"
  type = map(object({
    port   = number
    text   = optional(string, "Hello")
    memory = optional(number, 64)
  }))
  default = {
    dev  = { port = 8081 }
    test = { port = 8082, text = "Try me" }
    prod = { port = 8083, text = "Careful", memory = 128 }
  }
}

module "site" {
  source   = "./modules/site"
  for_each = var.sites
  name     = each.key
  port     = each.value.port
  text     = each.value.text
  memory   = each.value.memory
}

output "urls" {
  value = { for name, site in module.site : name => site.url }
}
