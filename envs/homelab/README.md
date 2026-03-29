# Homelab Environment

Terraform root module for your homelab deployment.

## Usage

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

The Talos template should be referenced by VMID (`900`) rather than by name.
More importantly, the template disk must live on shared storage such as `tank`.
If the template lives on `local-lvm`, Proxmox cannot clone it to `pve1` through `pve6`.

## Node Configuration Pattern

This environment uses one VM resource with `for_each = var.nodes`.
Each node is hard-coded in `terraform.tfvars` under the `nodes` map,
so every node can have unique values (target host, vmid, cpu, memory, ip, storage, cloud-init storage, etc).

This environment is configured for `network_mode = "static"` on the `192.168.1.0/24` network.
Use `network_mode = "dhcp"` only as a temporary fallback if you lose static addressing.
`cidr` and `gateway` are centralized under `cluster_network` for static mode.
Each VM also gets an explicit Cloud-Init CDROM device so Talos can consume NoCloud metadata on first boot.
The cloned node disks can stay on `local-lvm`; only the source template needs shared storage.

## .env Support

Use `.env` for sensitive/provider values through `TF_VAR_*` variables:

- `TF_VAR_pm_api_url`
- `TF_VAR_pm_api_token_id`
- `TF_VAR_pm_api_token_secret`
- `TF_VAR_pm_tls_insecure`

## Talos Bootstrap

After `terraform apply`, use outputs:

```bash
terraform output control_plane_ips
terraform output worker_ips
terraform output kube_api_endpoint
```

If you destroy and recreate the cluster, or change the control plane endpoint/subnet,
regenerate the files under `./talos` before applying configs again.

Then run:

```bash
talosctl gen config homelab-talos https://<cp-01-ip>:6443

talosctl apply-config --insecure --nodes "<cp-01-ip>" --file ./talos/controlplane.yaml
talosctl apply-config --insecure --nodes "<cp-02-ip>" --file ./talos/controlplane.yaml
talosctl apply-config --insecure --nodes "<cp-03-ip>" --file ./talos/controlplane.yaml

talosctl apply-config --insecure --nodes "<wk-01-ip>" --file ./talos/worker.yaml
talosctl apply-config --insecure --nodes "<wk-02-ip>" --file ./talos/worker.yaml
talosctl apply-config --insecure --nodes "<wk-03-ip>" --file ./talos/worker.yaml

talosctl bootstrap --nodes <cp-01-ip> --endpoints <cp-01-ip>
talosctl kubeconfig --talosconfig ./talos/talosconfig --nodes <cp-01-ip> --endpoints <cp-01-ip> ./talos/kubeconfig
KUBECONFIG=./talos/kubeconfig kubectl get nodes
```
