# backend.tf
terraform {
  backend "gcs" {
    bucket = "db-scalable-project-tfstate"
    prefix = "terraform/state"
  }
}
