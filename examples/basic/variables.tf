variable "name" {
  description = "Server name and resource prefix."
  type        = string
}

variable "server_type" {
  description = "Hetzner server type."
  type        = string
  default     = "cx22"
}

variable "location" {
  description = "Hetzner location."
  type        = string
  default     = "nbg1"
}

variable "ssh_public_keys" {
  description = "Public keys for the deploy user."
  type        = list(string)
}

variable "ssh_allowed_cidrs" {
  description = "CIDRs allowed to reach SSH."
  type        = list(string)
}
