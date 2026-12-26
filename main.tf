variable "project_id" {
  type = string
}

variable "ss_password" {
  type      = string
  sensitive = true
}

locals {
  region    = "asia-southeast1"
  zone      = "asia-southeast1-a"
  ss_port   = 443
  ss_method = "aes-256-gcm"
}

provider "google" {
  project = var.project_id
  region  = local.region
  zone    = local.zone
}

resource "google_service_account" "ss" {
  account_id   = "ss-server"
  display_name = "Shadowsocks server"
}

resource "google_compute_address" "static_ip" {
  name   = "ss-static-ip"
  region = local.region
}

resource "google_compute_firewall" "shadowsocks" {
  name    = "shadowsocks-firewall"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = [tostring(local.ss_port)]
  }

  # Public clients are not in the VPC, so source tags never matched them.
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["shadowsocks"]
}

resource "google_compute_firewall" "deny_admin" {
  name     = "shadowsocks-deny-ssh-rdp"
  network  = "default"
  priority = 900

  deny {
    protocol = "tcp"
    ports    = ["22", "3389"]
  }

  # Beats the default SSH and RDP allows, which have no target tag.
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["shadowsocks"]
}

moved {
  from = google_compute_firewall.default
  to   = google_compute_firewall.shadowsocks
}

resource "google_compute_instance" "ssserver" {
  name         = "ss-server"
  machine_type = "e2-micro"
  zone         = local.zone
  tags         = ["shadowsocks"]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }

  network_interface {
    network = "default"

    access_config {
      nat_ip = google_compute_address.static_ip.address
    }
  }

  service_account {
    email = google_service_account.ss.email
    scopes = [
      "https://www.googleapis.com/auth/logging.write",
      "https://www.googleapis.com/auth/monitoring.write",
    ]
  }

  metadata_startup_script = templatefile("${path.module}/init.tftpl", {
    config_json = jsonencode({
      server      = "0.0.0.0"
      server_port = local.ss_port
      password    = var.ss_password
      timeout     = 60
      method      = local.ss_method
    })
  })
}

output "ss_server_ip" {
  value = google_compute_address.static_ip.address
}

output "ss_server_port" {
  value = local.ss_port
}

output "ss_encrypt_method" {
  value = local.ss_method
}
