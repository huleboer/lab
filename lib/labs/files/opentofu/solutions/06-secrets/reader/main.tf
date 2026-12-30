# Two ways to read the same secret. Look in terraform.tfstate afterwards.
terraform {
  required_version = ">= 1.11"
  required_providers {
    vault = {
      source  = "hashicorp/vault"
      version = "~> 5.0"
    }
  }
}

variable "old_way" {
  type        = bool
  description = "Also read it with a data source, which leaves the password in the state"
  default     = false
}

data "vault_kv_secret_v2" "db" {
  count = var.old_way ? 1 : 0
  mount = "secret"
  name  = "app/db"
}

ephemeral "vault_kv_secret_v2" "db" {
  mount = "secret"
  name  = "app/db"
}

# An ephemeral value may go to a provider, a write-only argument or another ephemeral place. Here: a copy.
resource "vault_kv_secret_v2" "copy" {
  mount                = "secret"
  name                 = "report/db"
  data_json_wo         = jsonencode({ password = ephemeral.vault_kv_secret_v2.db.data["password"] })
  data_json_wo_version = 1
}
