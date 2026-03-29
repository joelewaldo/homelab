variable "talos_template_name" {
  description = "Existing Proxmox VM template name that contains the Talos image"
  type        = string
  default     = null
}

variable "talos_template_vmid" {
  description = "Existing Proxmox VM template VMID to clone from. Prefer this over name."
  type        = number
  default     = null
}

variable "nameservers" {
  description = "DNS servers for cloud-init metadata"
  type        = list(string)
  default     = ["1.1.1.1", "8.8.8.8"]
}

variable "network_mode" {
  description = "Node networking mode: static or dhcp"
  type        = string
  default     = "static"

  validation {
    condition     = contains(["static", "dhcp"], lower(var.network_mode))
    error_message = "network_mode must be either 'static' or 'dhcp'."
  }
}

variable "cluster_network" {
  description = "Shared cluster network settings for static node addressing"
  type = object({
    cidr    = number
    gateway = string
  })
}

variable "nodes" {
  description = "Hard-coded per-node definitions keyed by node ID"
  type = map(object({
    role        = string
    name        = optional(string)
    target_node = string
    vmid        = number
    ip          = string
    storage     = string
    cloudinit_storage = optional(string, "local-lvm")
    disk_size   = string
    bridge      = optional(string, "vmbr0")
    cpu_type    = optional(string, "host")
    cores       = optional(number, 4)
    memory_mb   = number
    onboot      = optional(bool, true)
  }))

  validation {
    condition     = alltrue([for n in values(var.nodes) : contains(["controlplane", "worker"], lower(n.role))])
    error_message = "Each node role must be either 'controlplane' or 'worker'."
  }

  validation {
    condition     = length([for n in values(var.nodes) : n if lower(n.role) == "controlplane"]) > 0
    error_message = "At least one controlplane node is required."
  }

  validation {
    condition     = length(distinct([for n in values(var.nodes) : n.vmid])) == length(values(var.nodes))
    error_message = "Each node must have a unique VMID."
  }

  validation {
    condition     = length(distinct([for n in values(var.nodes) : n.ip])) == length(values(var.nodes))
    error_message = "Each node must have a unique IP address."
  }
}
