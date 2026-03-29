# Talos on Proxmox (Terraform)

Repository structure:

- `envs/homelab`: run Terraform from here
- `modules/proxmox-talos-cluster`: reusable cluster module

## Pattern

The cluster module uses:

- a single `proxmox_vm_qemu` resource
- `for_each = var.nodes`
- per-node hard-coded config in the `nodes` map

This gives explicit per-node customization with less copy/paste.

## .env + tfvars

Use `.env` for sensitive/provider values (via `TF_VAR_*`) and keep node layout in `terraform.tfvars`.
Prefer `talos_template_vmid = 900` in `terraform.tfvars`, and keep the source template on shared storage so the cluster can clone it across nodes.

## Run

```bash
cd /Users/pez/Desktop/cs/homelab/envs/homelab
cp .env.example .env
cp terraform.tfvars.example terraform.tfvars
# edit .env and terraform.tfvars
set -a; source .env; set +a
terraform init
terraform plan
terraform apply
```
