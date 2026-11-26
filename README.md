# terraform-vps-module

A small, opinionated Terraform module that provisions a single hardened-by-default
VPS on Hetzner Cloud: server, firewall, SSH keys, optional data volume, and
cloud-init that creates a non-root user and leaves the machine ready for Ansible.

Sized for the common case — one box, one purpose — rather than pretending to be
a multi-cloud abstraction.

## What it creates

| Resource | Notes |
|---|---|
| `hcloud_server` | Ubuntu 24.04 by default, IPv4 and/or IPv6, optional backups |
| `hcloud_firewall` | SSH restricted to your CIDRs, 80/443 optional, no implicit allow-all |
| `hcloud_ssh_key` | One per public key supplied |
| `hcloud_volume` | Optional block volume, formatted ext4 and automounted |
| cloud-init | Deploy user with sudo, keys, timezone, unattended upgrades |

## Usage

```hcl
module "vps" {
  source = "github.com/ebrahim750/terraform-vps-module"

  name    = "web1"
  location = "nbg1"

  ssh_public_keys   = [file("~/.ssh/id_ed25519.pub")]
  ssh_allowed_cidrs = ["203.0.113.0/24"]
}
```

The provider reads `HCLOUD_TOKEN` from the environment. Do not put the token in
a `.tf` file or a `.tfvars` that gets committed.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | — | Hostname and resource prefix (required) |
| `server_type` | `string` | `cx22` | Hetzner server type |
| `location` | `string` | `nbg1` | `nbg1`, `fsn1`, `hel1`, `ash`, `hil`, `sin` |
| `image` | `string` | `ubuntu-24.04` | Base image |
| `ssh_public_keys` | `list(string)` | — | At least one required |
| `deploy_user` | `string` | `deploy` | Non-root user created by cloud-init |
| `ssh_allowed_cidrs` | `list(string)` | — | At least one required |
| `ssh_port` | `number` | `22` | Opened in the firewall |
| `allow_http` | `bool` | `true` | Open 80 and 443 |
| `enable_backups` | `bool` | `false` | Hetzner automatic backups |
| `enable_ipv4` | `bool` | `true` | Public IPv4 |
| `enable_ipv6` | `bool` | `true` | Public IPv6 |
| `volume_size` | `number` | `0` | Data volume in GB; 0 disables |
| `timezone` | `string` | `UTC` | System timezone |
| `labels` | `map(string)` | `{}` | Applied to every resource |
| `extra_firewall_rules` | `list(object)` | `[]` | Additional inbound rules |

## Outputs

| Name | Description |
|---|---|
| `server_id` | Hetzner server ID |
| `ipv4_address` | Public IPv4, or `null` |
| `ipv6_address` | Public IPv6, or `null` |
| `firewall_id` | Attached firewall ID |
| `volume_id` | Data volume ID, or `null` |
| `ssh_command` | Ready-to-run SSH command |
| `ansible_inventory` | Inventory fragment for the Ansible playbook |

## Design notes

**Validation instead of documentation.** `ssh_allowed_cidrs` cannot be empty.
Leaving SSH open to `0.0.0.0/0` is the single most common cloud misconfiguration,
so the module refuses to render rather than relying on the reader noticing a
comment. Same for keys: the module will not plan without at least one valid
public key.

**cloud-init does not enable the firewall.** It installs `ufw` but leaves it
off. Enabling ufw before the SSH port is known is how people lock themselves out
on first boot; the Ansible playbook turns it on once it knows the port. This is
the one place where completion is deliberately deferred to a second tool.

**`ignore_changes = [user_data]`.** Cloud-init only runs on first boot.
Without this, editing the template would show a permanent diff on every plan
with no effect on the running server.

**IPv6-only is supported.** `enable_ipv4 = false` gives a cheaper server; the
`ssh_command` output switches accordingly.

**No state backend is configured.** Backends are environment-specific. Add one
before the first real apply:

```hcl
terraform {
  backend "s3" {
    bucket = "my-tf-state"
    key    = "vps/terraform.tfstate"
    region = "eu-central-1"
  }
}
```

## Composing with Ansible

This module stops at "reachable machine with a deploy user". Hardening, Docker
and certificates belong to
[vps-provisioning-ansible](https://github.com/ebrahim750/vps-provisioning-ansible):

```bash
terraform apply -auto-approve
terraform output -raw ansible_inventory > ../ansible/inventory/prod/hosts.yml
cd ../ansible && ansible-playbook site.yml
```

## Validation

CI runs `terraform fmt -check -recursive` and `terraform validate` against the
module and the example.

```bash
terraform fmt -check -recursive
cd examples/basic && terraform init -backend=false && terraform validate
```

`plan` needs a real `HCLOUD_TOKEN`; CI does not run it.

## Licence

MIT
