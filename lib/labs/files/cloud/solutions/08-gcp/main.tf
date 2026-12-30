# Google's network is global and its subnets belong to a region: no zones here
resource "google_compute_network" "main" {
  name                    = "main"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "all" {
  for_each                 = { web = 0, data = 10 }
  name                     = each.key
  network                  = google_compute_network.main.id
  region                   = var.region
  ip_cidr_range            = cidrsubnet("10.40.0.0/16", 8, each.value)
  private_ip_google_access = true
}

resource "google_compute_firewall" "http" {
  name          = "http"
  network       = google_compute_network.main.name
  direction     = "INGRESS"
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["web"]
  allow {
    protocol = "tcp"
    ports    = ["80"]
  }
}

resource "google_service_account" "web" {
  account_id   = "web-server"
  display_name = "The web server"
}

resource "google_storage_bucket" "pages" {
  name                        = "${var.project}-pages"
  location                    = upper(var.region)
  force_destroy               = true
  uniform_bucket_level_access = true
  versioning {
    enabled = true
  }
  labels = { course = "cloud" }
}

resource "google_storage_bucket_object" "index" {
  bucket       = google_storage_bucket.pages.name
  name         = "index.html"
  content      = "<h1>From Cloud Storage</h1>\n"
  content_type = "text/html"
}

resource "google_storage_bucket_iam_member" "web_reads" {
  bucket = google_storage_bucket.pages.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.web.email}"
}

output "bucket" {
  value = google_storage_bucket.pages.url
}

output "subnets" {
  value = { for k, s in google_compute_subnetwork.all : k => s.ip_cidr_range }
}
