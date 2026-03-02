locals {
  control_plane_keys = sort([for k, v in var.nodes : k if lower(v.role) == "controlplane"])
  worker_keys        = sort([for k, v in var.nodes : k if lower(v.role) == "worker"])
}

output "control_plane_ips" {
  description = "Control plane node IPv4 addresses reported by Proxmox guest agent"
  value       = [for k in local.control_plane_keys : proxmox_vm_qemu.talos[k].default_ipv4_address]
}

output "worker_ips" {
  description = "Worker node IPv4 addresses reported by Proxmox guest agent"
  value       = [for k in local.worker_keys : proxmox_vm_qemu.talos[k].default_ipv4_address]
}

output "talos_endpoints" {
  description = "Talos API endpoints (control plane IPs)"
  value       = [for k in local.control_plane_keys : "${proxmox_vm_qemu.talos[k].default_ipv4_address}:50000"]
}

output "kube_api_endpoint" {
  description = "Suggested Kubernetes API endpoint"
  value       = "https://${proxmox_vm_qemu.talos[local.control_plane_keys[0]].default_ipv4_address}:6443"
}
