# Basic example

Provisions a single Hetzner Cloud server with a firewall, an SSH key per
provided public key, a 20 GB data volume, and cloud-init that creates the
`deploy` user.

```bash
export HCLOUD_TOKEN="..."
cp terraform.tfvars.example terraform.tfvars
$EDITOR terraform.tfvars        # real key, real CIDR

terraform init
terraform plan
terraform apply
```

The `ansible_inventory` output is ready to paste into the
[vps-provisioning-ansible](https://github.com/ebrahim750/vps-provisioning-ansible)
inventory, which then handles hardening, the firewall and Docker.
