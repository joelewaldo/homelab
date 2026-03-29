variable "pm_api_url" {
  description = "Proxmox API URL, e.g. https://pve.local:8006/api2/json"
  type        = string
}

variable "pm_api_token_id" {
  description = "Proxmox API token id, e.g. terraform-proxmox@pve!terraform"
  type        = string
}

variable "pm_api_token_secret" {
  description = "Proxmox API token secret"
  type        = string
  sensitive   = true
}

variable "pm_tls_insecure" {
  description = "Whether to skip TLS verification for Proxmox API"
  type        = bool
  default     = true
}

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
    disk_size   = string
    bridge      = optional(string, "vmbr0")
    cpu_type    = optional(string, "host")
    cores       = optional(number, 4)
    memory_mb   = number
    onboot      = optional(bool, true)
  }))
}
