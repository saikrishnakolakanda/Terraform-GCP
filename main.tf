# ============================================================
# VPC NETWORK
# ============================================================

resource "google_compute_network" "vpc" {
  name                    = var.vpc_name
  auto_create_subnetworks = false
}


# ============================================================
# APP SUBNET
# ============================================================

resource "google_compute_subnetwork" "app_subnet" {
  name          = var.app_subnet_name
  region        = var.region
  network       = google_compute_network.vpc.id
  ip_cidr_range = var.app_subnet_cidr
}


# ============================================================
# DATA SUBNET
# ============================================================

resource "google_compute_subnetwork" "data_subnet" {
  name          = var.data_subnet_name
  region        = var.region
  network       = google_compute_network.vpc.id
  ip_cidr_range = var.data_subnet_cidr
}


# ============================================================
# FIREWALL RULE - SSH
# ============================================================

resource "google_compute_firewall" "allow_ssh" {
  name    = "allow-ssh"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["0.0.0.0/0"]
}


# ============================================================
# FIREWALL RULE - HTTP
# ============================================================

resource "google_compute_firewall" "allow_http" {
  name    = "allow-http"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  source_ranges = ["0.0.0.0/0"]
}


# ============================================================
# SERVICE ACCOUNT
# ============================================================

resource "google_service_account" "vm_sa" {
  account_id   = "app-vm-sa"
  display_name = "Application VM Service Account"
}


# ============================================================
# PROJECT IAM ROLE
# Allow Service Account to read Cloud Storage objects
# ============================================================

resource "google_project_iam_member" "storage_viewer" {
  project = var.project_id
  role    = "roles/storage.objectViewer"
  member  = "serviceAccount:app-vm-sa@${var.project_id}.iam.gserviceaccount.com"
}


# ============================================================
# CLOUD ROUTER
# ============================================================

resource "google_compute_router" "router" {
  name    = "my-router"
  region  = var.region
  network = google_compute_network.vpc.id
}


# ============================================================
# CLOUD NAT
# ============================================================

resource "google_compute_router_nat" "nat" {
  name   = "my-nat"
  router = google_compute_router.router.name
  region = var.region

  nat_ip_allocate_option = "AUTO_ONLY"

  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  # NAT for APP subnet
  subnetwork {
    name                    = google_compute_subnetwork.app_subnet.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }

  # NAT for DATA subnet
  subnetwork {
    name                    = google_compute_subnetwork.data_subnet.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }
}


# ============================================================
# COMPUTE ENGINE VM
# ============================================================

resource "google_compute_instance" "app_vm" {
  name         = var.vm_name
  machine_type = var.machine_type
  zone         = var.zone
  allow_stopping_for_update = true

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2204-lts"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.app_subnet.id
  }

  # Attach Service Account to VM
  service_account {
    email  = google_service_account.vm_sa.email
    scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }
}


# ============================================================
# CLOUD STORAGE BUCKET
# ============================================================

resource "google_storage_bucket" "app_bucket" {
  name                        = var.bucket_name
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
}


# ============================================================
# BUCKET IAM
# Allow VM Service Account to read bucket objects
# ============================================================

resource "google_storage_bucket_iam_member" "bucket_access" {
  bucket = google_storage_bucket.app_bucket.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.vm_sa.email}"
}

