variable "resource_group_name" {
  default     = "Aks-RG"
  description = "Azure Resource Group Name for AKS"
  type        = string
}

variable "location" {
  default     = "centralindia"
  description = "Azure Location Name"
  type        = string
}

variable "environment" {
  default     = "qa"
  description = "Application Environment (e.g., prod, dev, qa)"
  type        = string
}

variable "log_analytics_workspace_name" {
  default     = "lgw-aks"
  description = "Log Analytics Workspace Name"
  type        = string
}

variable "aks_name" {
  default     = "aks"
  description = "AKS Display Name"
  type        = string
}

variable "aks_admin_aad_group" {
  description = "Object ID of the AKS Admin AAD group"
  type        = string
}

variable "system_node_subnet_id" {
  description = "ID of subnet to be used for system node pool"
  type        = string
}

variable "vm_size" {
  default     = "Standard_D2_v3"
  description = "VM Size for the Node Pool"
  type        = string
}

variable "node_os_disk_size" {
  default     = 30
  description = "Node OS Disk size in GB"
  type        = number
}

variable "ssh_admin_name" {
  default     = "aks-admin"
  description = "Admin name to be used for SSHing to the Nodes"
  type        = string
}

variable "ssh_pub_key" {
  description = "SSH Pub Key path"
  type        = string
}

variable "app_gateway_id" {
  description = "The ID of the Azure Application Gateway to integrate with AGIC."
  type        = string
}

variable "app_gateway_subnet_id" {
  description = "The ID of the subnet where the Application Gateway resides."
  type        = string
}