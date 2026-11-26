terraform {
  required_version = ">= 1.9.0"

  required_providers {
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = "~> 1.70"
    }
  }
}

# The provider reads HCLOUD_TOKEN from the environment.
provider "hcloud" {}

module "vps" {
  source = "../../"

  name        = var.name
  server_type = var.server_type
  location    = var.location

  ssh_public_keys   = var.ssh_public_keys
  ssh_allowed_cidrs = var.ssh_allowed_cidrs

  deploy_user = "deploy"
  timezone    = "Africa/Nairobi"

  allow_http     = true
  enable_backups = false
  enable_ipv4    = true
  enable_ipv6    = true

  volume_size = 20

  labels = {
    managed_by = "terraform"
    project    = var.name
  }
}
