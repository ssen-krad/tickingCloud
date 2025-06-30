output "aks_cluster_name" {
  description = "The name of the AKS cluster"
  value       = azurerm_kubernetes_cluster.delphi-aks.name
}

output "aks_cluster_id" {
  description = "The ID of the AKS cluster"
  value       = azurerm_kubernetes_cluster.delphi-aks.id
}

output "aks_cluster_kube_config" {
  description = "The kube_config for the AKS cluster"
  value       = azurerm_kubernetes_cluster.delphi-aks.kube_config_raw
  sensitive   = true
}

output "aks_cluster_fqdn" {
  description = "The FQDN of the AKS cluster"
  value       = azurerm_kubernetes_cluster.delphi-aks.fqdn
}

output "aks_cluster_node_resource_group" {
  description = "The auto-generated resource group for AKS nodes"
  value       = azurerm_kubernetes_cluster.delphi-aks.node_resource_group
}

output "ingress_application_gateway_identity_object_id" {
  value = azurerm_kubernetes_cluster.delphi-aks.ingress_application_gateway[0].ingress_application_gateway_identity[0].object_id
}