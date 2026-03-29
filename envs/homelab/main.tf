module "cluster" {
  source = "../../modules/proxmox-talos-cluster"

  talos_template_name = var.talos_template_name
  talos_template_vmid = var.talos_template_vmid
  nameservers         = var.nameservers
  network_mode        = var.network_mode
  cluster_network     = var.cluster_network

  nodes = var.nodes
}
