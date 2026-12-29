terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.0"
    }
  }
}

provider "google" {
  project = "airbnb-madrid-518002"
}

resource "google_bigquery_dataset" "airbnb" {
  dataset_id                  = "airbnb_madrid"
  location                    = "EU"
  description                 = "inside Airbnb dataset for Madrid"
  default_table_expiration_ms = 5184000000
}

resource "google_bigquery_table" "neighbourhoods" {
  dataset_id          = google_bigquery_dataset.airbnb.dataset_id
  table_id            = "neighbourhoods"
  deletion_protection = false

  schema = jsonencode([
    { name = "neighbourhood_group", type = "STRING" },
    { name = "neighbourhood", type = "STRING" }
  ])
}

resource "google_bigquery_table" "listings" {
  dataset_id          = google_bigquery_dataset.airbnb.dataset_id
  table_id            = "listings"
  deletion_protection = false

  schema = jsonencode([
    { name = "id", type = "INT64" },
    { name = "name", type = "STRING" },
    { name = "host_id", type = "INT64" },
    { name = "host_profile_id", type = "INT64" },
    { name = "host_name", type = "STRING" },
    { name = "neighbourhood_group", type = "STRING" },
    { name = "neighbourhood", type = "STRING" },
    { name = "latitude", type = "FLOAT64" },
    { name = "longitude", type = "FLOAT64" },
    { name = "room_type", type = "STRING" },
    { name = "price", type = "FLOAT64" },
    { name = "minimum_nights", type = "INT64" },
    { name = "number_of_reviews", type = "INT64" },
    { name = "last_review", type = "DATE" },
    { name = "reviews_per_month", type = "FLOAT64" },
    { name = "calculated_host_listings_count", type = "INT64" },
    { name = "availability_365", type = "INT64" },
    { name = "number_of_reviews_ltm", type = "INT64" },
    { name = "license", type = "STRING" },
  ])
}

resource "google_bigquery_table" "listings_clean" {
  dataset_id          = google_bigquery_dataset.airbnb.dataset_id
  table_id            = "listings_clean"
  deletion_protection = false
  depends_on          = [google_bigquery_table.listings]

  view {
    query          = "SELECT * EXCEPT (host_name) FROM `airbnb-madrid-518002.airbnb_madrid.listings` WHERE price is NULL OR price <= 5000"
    use_legacy_sql = false
  }
}