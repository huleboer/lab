terraform {
  required_version = ">= 1.6"
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

module "service" {
  source   = "./modules/service"
  for_each = { web = 8080, api = 8081, job = 8082 }
  name     = each.key
  port     = each.value
}

moved {
  from = random_pet.web
  to   = module.service["web"].random_pet.this
}
moved {
  from = local_file.web
  to   = module.service["web"].local_file.this
}
moved {
  from = random_pet.api
  to   = module.service["api"].random_pet.this
}
moved {
  from = local_file.api
  to   = module.service["api"].local_file.this
}
moved {
  from = random_pet.job
  to   = module.service["job"].random_pet.this
}
moved {
  from = local_file.job
  to   = module.service["job"].local_file.this
}
