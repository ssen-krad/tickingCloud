resource "azurerm_kubernetes_cluster" "delphi-aks" {
  name                = "${var.aks_name}-${var.environment}"
  kubernetes_version  = data.azurerm_kubernetes_service_versions.aks-latest-version.latest_version
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix          = "delphi-${var.environment}" # Optional
  sku_tier            = "Free"                      # Specifying the tier


  default_node_pool { # A mandatory block; creates the system/agent pool used to host system workloads - can additionally run app workloads, however it's recommended to create a separate one
    name                 = "workload"
    node_count           = 1
    vm_size              = var.vm_size
    auto_scaling_enabled = true
    max_count            = 2
    min_count            = 1
    os_disk_size_gb      = var.node_os_disk_size
    zones                = [1, 2, 3]
    type                 = "VirtualMachineScaleSets"
    vnet_subnet_id       = var.system_node_subnet_id

    # Useful for specfying the affinity
    node_labels = {
      "nodepool-type" = "workload"
      "environment"   = var.environment
      "nodepoolos"    = "linux"
      "app"           = "system"
    }

    # Tags associated with this nodepool
    tags = {
      "nodepool-type" : "workload"
      "environment" : var.environment
      "nodepoolos" : "linux"
      "app" : "system"
    }

  }

  ingress_application_gateway {
    gateway_id = var.app_gateway_id
    #subnet_id  = var.app_gateway_subnet_id -- either gateway_id or subnet_id is needed to be specified

  }

  # Creates the cluster with a system managed identity
  identity {
    type = "SystemAssigned"
  }

  # Tags associated with the cluster
  tags = {
    "environment" : var.environment
  }

  # Helps in case of direct ssh to the node(s)
  linux_profile {
    admin_username = var.ssh_admin_name
    ssh_key {
      key_data = var.ssh_pub_key
    }
  }
  # To integrate Azure AD with k8s RBAC
  azure_active_directory_role_based_access_control {
    admin_group_object_ids = [var.aks_admin_aad_group]
  }

  network_profile {
    network_plugin    = "azure" # kubenet -> CNI overlay; azure -> CNI node subnet
    load_balancer_sku = "standard"
  }

}

# Azure Log Analytics workspace for monitoring
resource "azurerm_log_analytics_workspace" "delphi-log-analytics-workspace" {
  name                = "${var.log_analytics_workspace_name}-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  tags = {
    "environment" : var.environment
  }
}

# This maps the log analytics workspace with AKS to use AMA(new) agent to collect the logs
# Can specify what logs to fetch & collect
resource "azurerm_monitor_diagnostic_setting" "aks_diag" {
  name                       = "aks-diagnostics"
  target_resource_id         = azurerm_kubernetes_cluster.delphi-aks.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.delphi-log-analytics-workspace.id

  enabled_log {
    category = "kube-apiserver"
  }
  enabled_log {
    category = "cluster-autoscaler"
  }
  enabled_log {
    category = "kube-controller-manager"
  }
  enabled_log {
    category = "kube-scheduler"
  }
}

