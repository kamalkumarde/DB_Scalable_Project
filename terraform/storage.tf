# storage.tf

resource "google_storage_bucket" "bronze_landing" {
  name          = "bronze-landing-${var.project_id}" 
  location      = var.region
  force_destroy = false # Safety first: don't let terraform delete raw data easily

  uniform_bucket_level_access = true

  versioning {
    enabled = true # Essential for 2026: recover from accidental overwrites
  }

  lifecycle_rule {
    condition {
      age = 90 # Move data older than 90 days to cheaper storage
    }
    action {
      type          = "SetStorageClass"
      storage_class = "NEARLINE"
    }
  }
}
