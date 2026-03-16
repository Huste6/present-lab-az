resource "azurerm_service_plan" "this" {
  name                = var.plan_name
  location            = var.location
  resource_group_name = var.resource_group_name
  os_type             = var.plan_os_type
  sku_name            = var.plan_sku_name
  tags                = var.tags
}

resource "azurerm_linux_web_app" "this" {
  name                = var.app_name
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = azurerm_service_plan.this.id
  https_only          = true

  public_network_access_enabled = var.public_network_access_enabled

  site_config {
    always_on              = true
    vnet_route_all_enabled = true # route outbound qua vnet integration
    application_stack {
      node_version = var.node_version
    }
  }

  # App settings with Key Vault reference for DB connection string and storage account details
  app_settings = {
    "WEBSITE_NODE_DEFAULT_VERSION"   = "~20"
    "SCM_DO_BUILD_DURING_DEPLOYMENT" = "true"
    "WEBSITE_DNS_SERVER"             = "168.63.129.16"
    # KV reference — App Service fetches secret automatically
    "DB_CONNECTION_STRING" = "@Microsoft.KeyVault(VaultName=${var.keyvault_name};SecretName=db-connection-string)"
    "STORAGE_ACCOUNT_NAME" = var.storage_account_name
    "STORAGE_CONTAINER"    = var.storage_container_name
  }

  # Bật SystemAssigned Managed Identity
  identity {
    type = "SystemAssigned"
  }

  tags = var.tags
}

# VNet Integration — outbound traffic flows through integration subnet
resource "azurerm_app_service_virtual_network_swift_connection" "this" {
  app_service_id = azurerm_linux_web_app.this.id
  subnet_id      = var.integration_subnet_id
}
