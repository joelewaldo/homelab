resource "proxmox_vm_qemu" "talos" {
  for_each = var.nodes

  name        = coalesce(each.value.name, each.key)
  target_node = each.value.target_node
  vmid        = each.value.vmid

  clone      = var.talos_template_vmid == null ? var.talos_template_name : null
  clone_id   = var.talos_template_vmid
  full_clone = true

  start_at_node_boot = each.value.onboot
  boot               = "order=scsi0;net0"
  os_type            = "cloud-init"
  agent              = 1
  define_connection_info = lower(var.network_mode) == "dhcp"
  skip_ipv6          = true
  scsihw             = "virtio-scsi-single"

  memory  = each.value.memory_mb
  balloon = 0

  cpu {
    cores   = each.value.cores
    sockets = 1
    type    = each.value.cpu_type
  }

  ciuser    = "talos"
  ipconfig0 = lower(var.network_mode) == "dhcp" ? "ip=dhcp" : "ip=${each.value.ip}/${var.cluster_network.cidr},gw=${var.cluster_network.gateway}"

  nameserver = join(" ", var.nameservers)

  network {
    id     = 0
    model  = "virtio"
    bridge = each.value.bridge
  }

  disk {
    slot    = "scsi0"
    type    = "disk"
    storage = each.value.storage
    size    = each.value.disk_size
  }

  # Talos NoCloud metadata is delivered via a cloud-init CDROM device.
  disk {
    slot    = "ide2"
    type    = "cloudinit"
    storage = each.value.cloudinit_storage
  }
}
