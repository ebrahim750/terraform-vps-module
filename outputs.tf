output "server_id" {
  description = "Hetzner server ID."
  value       = hcloud_server.this.id
}

output "ipv4_address" {
  description = "Public IPv4 address, or null when IPv6-only."
  value       = var.enable_ipv4 ? hcloud_server.this.ipv4_address : null
}

output "ipv6_address" {
  description = "Public IPv6 address, or null when IPv6 is disabled."
  value       = var.enable_ipv6 ? hcloud_server.this.ipv6_address : null
}

output "firewall_id" {
  description = "ID of the firewall attached to the server."
  value       = hcloud_firewall.this.id
}

output "volume_id" {
  description = "ID of the data volume, or null when disabled."
  value       = var.volume_size > 0 ? hcloud_volume.data[0].id : null
}

output "ssh_command" {
  description = "Ready-to-run SSH command once cloud-init finishes."
  value       = var.enable_ipv4 ? "ssh -p ${var.ssh_port} ${var.deploy_user}@${hcloud_server.this.ipv4_address}" : "ssh -p ${var.ssh_port} ${var.deploy_user}@${hcloud_server.this.ipv6_address}"
}

output "ansible_inventory" {
  description = "Inventory fragment that can be pasted into the Ansible project's hosts.yml."
  value       = <<-EOT
    vps:
      hosts:
        ${var.name}:
          ansible_host: ${var.enable_ipv4 ? hcloud_server.this.ipv4_address : hcloud_server.this.ipv6_address}
          ansible_user: ${var.deploy_user}
          ansible_port: ${var.ssh_port}
  EOT
}
