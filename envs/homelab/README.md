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

## Node Configuration Pattern

This environment uses one VM resource with `for_each = var.nodes`.
Each node is hard-coded in `terraform.tfvars` under the `nodes` map,
so every node can have unique values (target host, vmid, cpu, memory, ip, storage, etc).

Set `network_mode = "dhcp"` for temporary DHCP-based addresses, or `network_mode = "static"` to use node `ip` plus shared `cluster_network`.
`cidr` and `gateway` are centralized under `cluster_network` for static mode.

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

Then run:

```bash
talosctl gen config homelab-talos https://<cp-01-ip>:6443

for ip in <cp-01-ip> <cp-02-ip> <cp-03-ip>; do
  talosctl apply-config --insecure --nodes "$ip" --file ./talos/controlplane.yaml
done

for ip in <wk-01-ip> <wk-02-ip> <wk-03-ip>; do
  talosctl apply-config --insecure --nodes "$ip" --file ./talos/worker.yaml
done

talosctl bootstrap --nodes <cp-01-ip> --endpoints <cp-01-ip>
talosctl kubeconfig --talosconfig ./talos/talosconfig --nodes <cp-01-ip> --endpoints <cp-01-ip> ./talos/kubeconfig
KUBECONFIG=./talos/kubeconfig kubectl get nodes
```
