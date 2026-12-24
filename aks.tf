resource "azurerm_kubernetes_cluster" "aks" {
  name                = var.aks_name
  location            = azurerm_resource_group.aks.location
  resource_group_name = azurerm_resource_group.aks.name
  dns_prefix          = "${var.project}-${var.environment}"
  kubernetes_version  = var.kubernetes_version

  role_based_access_control_enabled = true
  local_account_disabled            = true

  # Azure CNI Overlay conserves VNet IP space for pod addressing.
  network_profile {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    network_policy      = "azure"
    load_balancer_sku   = "standard"
    service_cidr        = var.service_cidr
    dns_service_ip      = var.dns_service_ip
    pod_cidr            = var.pod_cidr
    outbound_type       = "loadBalancer"
  }

  default_node_pool {
    name                 = "system"
    vm_size              = var.system_vm_size
    vnet_subnet_id       = azurerm_subnet.aks.id
    node_count           = var.system_node_count
    auto_scaling_enabled = true
    min_count            = var.system_min_count
    max_count            = var.system_max_count
    os_sku               = "Ubuntu"
    type                 = "VirtualMachineScaleSets"
    zones                = ["1", "2", "3"]
    max_pods             = 50

    upgrade_settings {
      max_surge = "10%"
    }

    tags = local.common_tags
  }

  identity {
    type = "SystemAssigned"
  }
    node_provisioning_profile {
    mode = "Manual"
  }

  azure_active_directory_role_based_access_control {
    azure_rbac_enabled     = true
    admin_group_object_ids = var.aks_admin_group_object_ids
  }

  oidc_issuer_enabled       = true
  workload_identity_enabled = true

  # Enables the Azure Key Vault Secrets Store CSI Driver addon.
  key_vault_secrets_provider {
    secret_rotation_enabled = true
  }

  oms_agent {
    log_analytics_workspace_id = azurerm_log_analytics_workspace.aks.id
  }

  api_server_access_profile {
    authorized_ip_ranges = var.api_server_authorized_ip_ranges
  }

  tags = local.common_tags

  depends_on = [
    azurerm_subnet.aks,
    azurerm_log_analytics_workspace.aks
  ]

  lifecycle {
    prevent_destroy = true
  }
}


resource "azurerm_kubernetes_cluster_node_pool" "user" {
  name                  = "userpool"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.aks.id
  vm_size               = var.user_vm_size
  mode                  = "User"
  os_type               = "Linux"
  os_sku                = "Ubuntu"
  vnet_subnet_id        = azurerm_subnet.aks.id

  auto_scaling_enabled = true
  node_count           = var.user_node_count
  min_count            = var.user_min_count
  max_count            = var.user_max_count
  max_pods             = 50
  zones                = ["1", "2", "3"]

  upgrade_settings {
    max_surge = "10%"
  }

  tags = local.common_tags

  lifecycle {
    prevent_destroy = true
  }
}

