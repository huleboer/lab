terraform {
  required_version = ">= 1.10"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.12"
    }
  }
}

variable "target" {
  description = "local: the emulator. real: Google Cloud, with your login ('gcloud auth application-default login') and your bill"
  type        = string
  default     = "local"
  validation {
    condition     = contains(["local", "real"], var.target)
    error_message = "The target must be local or real."
  }
}

variable "project" {
  description = "For target=real: the ID of your project"
  type        = string
  default     = "course-local"
}

variable "region" {
  description = "europe-north1 is Finland, europe-north2 Stockholm"
  type        = string
  default     = "europe-north1"
}

locals {
  emulated = var.target == "local"
  gcp      = "http://localhost:4588"
}

provider "google" {
  project      = var.project
  region       = var.region
  access_token = local.emulated ? "not-checked-by-the-emulator" : null

  storage_custom_endpoint          = local.emulated ? "${local.gcp}/storage/v1/" : null
  compute_custom_endpoint          = local.emulated ? "${local.gcp}/compute/v1/" : null
  iam_custom_endpoint              = local.emulated ? "${local.gcp}/" : null
  iam_beta_custom_endpoint         = local.emulated ? "${local.gcp}/v1/" : null # service accounts, oddly enough
  pubsub_custom_endpoint           = local.emulated ? "${local.gcp}/v1/" : null
  secret_manager_custom_endpoint   = local.emulated ? "${local.gcp}/v1/" : null
  resource_manager_custom_endpoint = local.emulated ? "${local.gcp}/v1/" : null
}
