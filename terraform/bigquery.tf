# bigquery.tf

# --- SILVER LAYER: Cleaned & Standardized Data ---
resource "google_bigquery_dataset" "silver_layer" {
  dataset_id                  = "silver_enriched"
  friendly_name               = "Silver Layer"
  description                 = "Cleaned, deduplicated, and standardized data"
  location                    = var.region
  delete_contents_on_destroy = false # Safety: do not delete tables if dataset is removed

  labels = {
    env   = "dev"
    layer = "silver"
  }
}

# --- GOLD LAYER: Business Ready / Aggregated Data ---
resource "google_bigquery_dataset" "gold_layer" {
  dataset_id                  = "gold_curated"
  friendly_name               = "Gold Layer"
  description                 = "Final business-ready tables and marts"
  location                    = var.region
  delete_contents_on_destroy = false

  labels = {
    env   = "dev"
    layer = "gold"
  }
}

# --- IAM: Granting the Deployer access to manage these ---
#resource "google_bigquery_dataset_access" "deployer_access_silver" {
 # dataset_id = google_bigquery_dataset.silver_layer.dataset_id
 # role       = "OWNER"
 # user_by_email = "kamalkumar.madhavan@gmail.com"
#}

#resource "google_bigquery_dataset_access" "deployer_access_gold" {
  #dataset_id = google_bigquery_dataset.gold_layer.dataset_id
  #role       = "OWNER"
#  user_by_email = "kamalkumar.madhavan@gmail.com"
#}

# bigquery.tf (Append this to the bottom)

resource "google_bigquery_table" "external_sample_table" {
  dataset_id = google_bigquery_dataset.silver_layer.dataset_id
  table_id   = "bronze_transactions_external"
  
  # Deletion protection is a must for 2026 production setups
  deletion_protection = false 

  external_data_configuration {
    autodetect    = true
    source_format = "CSV"
    
    # Path to your data in the Bronze bucket
    source_uris = [
      "gs://${google_storage_bucket.bronze_landing.name}/raw_transactions/*.csv"
    ]

    csv_options {
      quote             = "\""
      skip_leading_rows = 1 # Skip the header row
    }
  }
}