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
  default     = "dev"
  description = "Application Environment. Ex: Prod, Dev, QA etc"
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

variable "aks_node_subnet_name_1" {
  description = "Name of the first private subnet for AKS nodes"
  type        = string
}
variable "aks_node_subnet_address_prefix_1" {
  description = "Address prefix for the first private subnet for AKS nodes"
  type        = string
}
variable "aks_node_subnet_name_2" {
  description = "Name of the second private subnet for AKS nodes"
  type        = string
}
variable "aks_node_subnet_address_prefix_2" {
  description = "Address prefix for the second private subnet for AKS nodes"
  type        = string
}
variable "app_gateway_subnet_name_1" {
  description = "Name of the first public subnet for App Gateway"
  type        = string
}
variable "app_gateway_subnet_address_prefix_1" {
  description = "Address prefix for the first public subnet for App Gateway"
  type        = string
}
variable "app_gateway_subnet_name_2" {
  description = "Name of the second public subnet for App Gateway"
  type        = string
}
variable "app_gateway_subnet_address_prefix_2" {
  description = "Address prefix for the second public subnet for App Gateway"
  type        = string
}

variable "vnet_name" {
  default     = "delphi-vnet"
  description = "Vnet where the resources will be deployed"
  type        = string
}

variable "vnet_address_space" {
  default     = "10.9.0.0/16"
  description = "Vnet CIDR Range"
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

variable "app_gateway_name" {
  default     = "delphi-agic"
  description = "Name of the Application Gateway to be used with AGIC"
  type        = string
}
