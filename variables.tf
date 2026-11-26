variable "name" {
  description = "Hostname and resource prefix for the server."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$", var.name))
    error_message = "Use lowercase letters, digits and hyphens only; 1-63 characters."
  }
}

variable "server_type" {
  description = "Hetzner server type. cx22 is the cheapest option with 2 vCPU / 4 GB."
  type        = string
  default     = "cx22"
}

variable "location" {
  description = "Hetzner location identifier (nbg1, fsn1, hel1, ash, hil)."
  type        = string
  default     = "nbg1"

  validation {
    condition     = contains(["nbg1", "fsn1", "hel1", "ash", "hil", "sin"], var.location)
    error_message = "location must be one of: nbg1, fsn1, hel1, ash, hil, sin."
  }
}

variable "image" {
  description = "Base image for the server."
  type        = string
  default     = "ubuntu-24.04"
}

variable "ssh_public_keys" {
  description = "Public keys installed for the deploy user. At least one is required."
  type        = list(string)

  validation {
    condition     = length(var.ssh_public_keys) > 0
    error_message = "Provide at least one SSH public key; otherwise the server is unreachable."
  }

  validation {
    condition     = alltrue([for k in var.ssh_public_keys : can(regex("^(ssh-ed25519|ssh-rsa|ecdsa-sha2-nistp256) ", k))])
    error_message = "Every key must start with ssh-ed25519, ssh-rsa or ecdsa-sha2-nistp256."
  }
}

variable "deploy_user" {
  description = "Non-root user created by cloud-init."
  type        = string
  default     = "deploy"
}

variable "ssh_allowed_cidrs" {
  description = "CIDRs permitted to reach the SSH port. Never leave this as 0.0.0.0/0 on a public host."
  type        = list(string)
  default     = []

  validation {
    condition     = length(var.ssh_allowed_cidrs) > 0
    error_message = "Set ssh_allowed_cidrs to your own address ranges."
  }
}

variable "ssh_port" {
  description = "SSH port opened in the firewall. Must match the Ansible playbook's ssh_port."
  type        = number
  default     = 22
}

variable "allow_http" {
  description = "Open ports 80 and 443 to the internet."
  type        = bool
  default     = true
}

variable "enable_backups" {
  description = "Enable Hetzner automatic backups (adds 20% to the server price)."
  type        = bool
  default     = false
}

variable "enable_ipv4" {
  description = "Attach a public IPv4 address. Disable for IPv6-only, which is cheaper."
  type        = bool
  default     = true
}

variable "enable_ipv6" {
  description = "Attach a public IPv6 address."
  type        = bool
  default     = true
}

variable "volume_size" {
  description = "Size in GB of an additional block volume. 0 disables it."
  type        = number
  default     = 0
}

variable "timezone" {
  description = "System timezone written by cloud-init."
  type        = string
  default     = "UTC"
}

variable "labels" {
  description = "Hetzner labels applied to every resource."
  type        = map(string)
  default     = {}
}

variable "extra_firewall_rules" {
  description = "Additional inbound rules appended to the firewall."
  type = list(object({
    description = string
    direction   = optional(string, "in")
    protocol    = string
    port        = optional(string)
    source_ips  = list(string)
  }))
  default = []
}
