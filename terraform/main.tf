# Resource Group Definition
resource "azurerm_resource_group" "delphi-aks-rg" {
  name     = "${var.resource_group_name}-${var.environment}"
  location = var.location
  tags = {
    "environment" : var.environment
  }
}

# Virtual Network and Subnets Definitions
# This is crucial as the AKS module needs the subnet ID to deploy nodes.
# And the App Gateway will need its own subnet.
resource "azurerm_virtual_network" "delphi-vnet" {
  name                = "${var.vnet_name}-${var.environment}"
  location            = var.location
  resource_group_name = azurerm_resource_group.delphi-aks-rg.name
  address_space       = [var.vnet_address_space]
  tags = {
    "environment" : var.environment
  }
}

resource "azurerm_subnet" "aks_nodes_subnet_1" {
  name                 = var.aks_node_subnet_name_1
  resource_group_name  = azurerm_resource_group.delphi-aks-rg.name
  virtual_network_name = azurerm_virtual_network.delphi-vnet.name
  address_prefixes     = [var.aks_node_subnet_address_prefix_1]

}

resource "azurerm_subnet" "aks_nodes_subnet_2" {
  name                 = var.aks_node_subnet_name_2
  resource_group_name  = azurerm_resource_group.delphi-aks-rg.name
  virtual_network_name = azurerm_virtual_network.delphi-vnet.name
  address_prefixes     = [var.aks_node_subnet_address_prefix_2]

}


resource "azurerm_subnet" "app_gateway_subnet_1" {
  name                 = var.app_gateway_subnet_name_1
  resource_group_name  = azurerm_resource_group.delphi-aks-rg.name
  virtual_network_name = azurerm_virtual_network.delphi-vnet.name
  address_prefixes     = [var.app_gateway_subnet_address_prefix_1]

}

resource "azurerm_subnet" "app_gateway_subnet_2" {
  name                 = var.app_gateway_subnet_name_2
  resource_group_name  = azurerm_resource_group.delphi-aks-rg.name
  virtual_network_name = azurerm_virtual_network.delphi-vnet.name
  address_prefixes     = [var.app_gateway_subnet_address_prefix_2]


}

# Public IP for Application Gateway Frontend
resource "azurerm_public_ip" "app_gateway_ip" {
  name                = "${var.app_gateway_name}-public-ip-${var.environment}"
  location            = var.location
  resource_group_name = azurerm_resource_group.delphi-aks-rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags = {
    environment : var.environment
  }
}

# Azure Application Gateway Resource
resource "azurerm_application_gateway" "delphi_agic" {
  name                = var.app_gateway_name
  resource_group_name = azurerm_resource_group.delphi-aks-rg.name
  location            = var.location
  sku {
    name     = "Standard_v2"
    tier     = "Standard_v2"
    capacity = 1
  }
  tags = {
    environment : var.environment
  }

  gateway_ip_configuration {
    name      = "ip-configuration"
    subnet_id = azurerm_subnet.app_gateway_subnet_1.id # Use the ID of your dedicated app-gateway subnet
  }

  frontend_port {
    name = "http-port"
    port = 80
  }

  frontend_ip_configuration {
    name                 = "frontend-ip-configuration"
    public_ip_address_id = azurerm_public_ip.app_gateway_ip.id
  }

  backend_address_pool {
    name = "aks-agic-backend-pool" # AGIC will manage this
  }

  backend_http_settings {
    name                                = "aks-agic-http-setting" # AGIC will manage this
    port                                = 80
    protocol                            = "Http"
    cookie_based_affinity               = "Disabled"
    request_timeout                     = 20
    probe_name                          = "aks-agic-probe"
    pick_host_name_from_backend_address = true
  }
  probe {
    name                                      = "aks-agic-probe"
    protocol                                  = "Http"
    path                                      = "/"
    interval                                  = 30
    timeout                                   = 30
    unhealthy_threshold                       = 3
    pick_host_name_from_backend_http_settings = true
  }
  http_listener {
    name                           = "http-listener"
    frontend_ip_configuration_name = "frontend-ip-configuration"
    frontend_port_name             = "http-port"
    protocol                       = "Http"
  }

  request_routing_rule {
    name                       = "rule1"
    rule_type                  = "Basic"
    http_listener_name         = "http-listener"
    backend_address_pool_name  = "aks-agic-backend-pool"
    backend_http_settings_name = "aks-agic-http-setting"
    priority                   = 100
  }
}

# Calling the AKS cluster module
module "aks_cluster" {
  # The 'source' argument points to the local path of your module directory.
  # Use the relative path from the current main.tf file.
  source = "./modules/aks cluster" # If your folder name has a space, include it.

  # Input Variables for the AKS Module
  # These variables are defined in modules/aks-cluster/variables.tf
  # You pass values to them from your root variables or from other resources defined in this root main.tf (like subnet IDs)

  resource_group_name          = azurerm_resource_group.delphi-aks-rg.name
  location                     = var.location
  environment                  = var.environment
  log_analytics_workspace_name = var.log_analytics_workspace_name
  aks_name                     = var.aks_name
  aks_admin_aad_group          = var.aks_admin_aad_group
  system_node_subnet_id        = azurerm_subnet.aks_nodes_subnet_1.id
  vm_size                      = var.vm_size
  node_os_disk_size            = var.node_os_disk_size
  ssh_admin_name               = var.ssh_admin_name
  ssh_pub_key                  = var.ssh_pub_key
  app_gateway_id               = azurerm_application_gateway.delphi_agic.id
  app_gateway_subnet_id        = azurerm_subnet.app_gateway_subnet_1.id

}

# Role assignment for AGIC MSI over the App Gateway
resource "azurerm_role_assignment" "agic_contributor_appgw" {
  scope                = azurerm_application_gateway.delphi_agic.id
  role_definition_name = "Contributor"
  principal_id         = module.aks_cluster.ingress_application_gateway_identity_object_id
}

resource "azurerm_role_assignment" "agic_reader_rg" {
  scope                = azurerm_resource_group.delphi-aks-rg.id
  role_definition_name = "Reader"
  principal_id         = module.aks_cluster.ingress_application_gateway_identity_object_id
}

# Role assignment for AGIC MSI over the App Gateway subnet, For AGIC to deploy and update the gateway, it needs access to that subnet for key operations
resource "azurerm_role_assignment" "agic_contributor_agicSubnet1" {
  scope                = azurerm_subnet.app_gateway_subnet_1.id
  role_definition_name = "Network Contributor"
  principal_id         = module.aks_cluster.ingress_application_gateway_identity_object_id
}