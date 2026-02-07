# providers.tf

terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0" # Modern 2026 version constraint
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}
