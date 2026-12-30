terraform {
  required_version = ">= 1.10"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16"
    }
  }
}

variable "target" {
  description = "local: the emulator. real: Azure, with your login ('az login') and your bill"
  type        = string
  default     = "local"
  validation {
    condition     = contains(["local", "real"], var.target)
    error_message = "The target must be local or real."
  }
}

variable "subscription_id" {
  description = "For target=real: 'az account show --query id'"
  type        = string
  default     = null
}

variable "location" {
  type    = string
  default = "norwayeast"
}

locals {
  emulated = var.target == "local"
}

provider "azurerm" {
  features {}
  use_cli         = !local.emulated
  environment     = local.emulated ? "stack" : "public"
  metadata_host   = local.emulated ? "localhost:4577" : null
  subscription_id = local.emulated ? "00000000-0000-0000-0000-000000000001" : var.subscription_id
  tenant_id       = local.emulated ? "00000000-0000-0000-0000-000000000002" : null
  client_id       = local.emulated ? "11111111-1111-1111-1111-111111111111" : null
  client_secret   = local.emulated ? "floci-az-dev-secret" : null # the emulator's own, known to everybody
}
