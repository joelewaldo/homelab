output "control_plane_ips" {
  value       = module.cluster.control_plane_ips
  description = "Control plane node IP addresses"
}

output "worker_ips" {
  value       = module.cluster.worker_ips
  description = "Worker node IP addresses"
}

output "talos_endpoints" {
  value       = module.cluster.talos_endpoints
  description = "Talos API endpoints"
}

output "kube_api_endpoint" {
  value       = module.cluster.kube_api_endpoint
  description = "Suggested Kubernetes API endpoint"
}
