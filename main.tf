locals {
  firewall_rules = concat(
    [
      {
        description = "SSH"
        direction   = "in"
        protocol    = "tcp"
        port        = tostring(var.ssh_port)
        source_ips  = var.ssh_allowed_cidrs
      },
    ],
    var.allow_http ? [
      {
        description = "HTTP"
        direction   = "in"
        protocol    = "tcp"
        port        = "80"
        source_ips  = ["0.0.0.0/0", "::/0"]
      },
      {
        description = "HTTPS"
        direction   = "in"
        protocol    = "tcp"
        port        = "443"
        source_ips  = ["0.0.0.0/0", "::/0"]
      },
    ] : [],
    [for r in var.extra_firewall_rules : {
      description = r.description
      direction   = r.direction
      protocol    = r.protocol
      port        = r.port
      source_ips  = r.source_ips
    }]
  )
}

resource "hcloud_ssh_key" "deploy" {
  for_each = { for idx, key in var.ssh_public_keys : idx => key }

  name       = "${var.name}-${each.key}"
  public_key = each.value
  labels     = var.labels
}

resource "hcloud_firewall" "this" {
  name   = "${var.name}-fw"
  labels = var.labels

  dynamic "rule" {
    for_each = local.firewall_rules

    content {
      description = rule.value.description
      direction   = rule.value.direction
      protocol    = rule.value.protocol
      port        = rule.value.port
      source_ips  = rule.value.source_ips
    }
  }
}

resource "hcloud_server" "this" {
  name         = var.name
  server_type  = var.server_type
  image        = var.image
  location     = var.location
  labels       = var.labels
  backups      = var.enable_backups
  firewall_ids = [hcloud_firewall.this.id]

  public_net {
    ipv4_enabled = var.enable_ipv4
    ipv6_enabled = var.enable_ipv6
  }

  ssh_keys = [for k in hcloud_ssh_key.deploy : k.id]

  user_data = templatefile("${path.module}/templates/cloud-init.yaml.tftpl", {
    hostname    = var.name
    deploy_user = var.deploy_user
    ssh_keys    = var.ssh_public_keys
    timezone    = var.timezone
    ssh_port    = var.ssh_port
  })

  lifecycle {
    ignore_changes = [user_data]
  }
}

resource "hcloud_volume" "data" {
  count = var.volume_size > 0 ? 1 : 0

  name     = "${var.name}-data"
  size     = var.volume_size
  location = var.location
  format   = "ext4"

  labels = var.labels
}

resource "hcloud_volume_attachment" "data" {
  count = var.volume_size > 0 ? 1 : 0

  volume_id = hcloud_volume.data[0].id
  server_id = hcloud_server.this.id
  automount = true
}
