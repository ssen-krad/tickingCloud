data "azurerm_kubernetes_service_versions" "aks-latest-version" {
  location        = var.location
  include_preview = false
}