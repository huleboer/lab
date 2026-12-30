# Makes a password and puts it in OpenBao. It is never in the state, nor in the plan.
# BAO/VAULT address and token come from VAULT_ADDR and VAULT_TOKEN.
terraform {
  required_version = ">= 1.11" # write-only arguments
  required_providers {
    vault = {
      source  = "hashicorp/vault" # OpenBao speaks the same language
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
  }
}

variable "password_version" {
  type        = number
  description = "Raise it by one to change the password"
  default     = 1
}

ephemeral "random_password" "db" { # made anew each time, and remembered by nobody
  length  = 24
  special = false
}

resource "vault_kv_secret_v2" "db" {
  mount = "secret"
  name  = "app/db"

  data_json_wo         = jsonencode({ user = "app", password = ephemeral.random_password.db.result })
  data_json_wo_version = var.password_version # OpenTofu can't see the secret, so this says when to send it
}
