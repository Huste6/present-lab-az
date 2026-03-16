resource "random_string" "naming_suffix" {
  length  = 6
  lower   = true
  upper   = false
  numeric = true
  special = false
}

module "sql" {
  source                        = "../../modules/sql"
  server_name                   = local.sql_server_name
  database_name                 = local.sql_database_name
  server_version                = local.sql_version
  database_sku_name             = local.sql_sku_name
  public_network_access_enabled = false
  allow_all_firewall            = false
  resource_group_name           = data.terraform_remote_state.foundation.outputs.rg_name
  location                      = local.sql_location
  tags                          = local.tags
}

module "storage" {
  source                        = "../../modules/storage"
  storage_account_name          = local.storage_account_name
  account_tier                  = local.storage_account_tier
  account_replication_type      = local.storage_account_replication
  container_access_type         = local.storage_container_access
  public_network_access_enabled = false
  resource_group_name           = data.terraform_remote_state.foundation.outputs.rg_name
  location                      = data.terraform_remote_state.foundation.outputs.location
  tags                          = local.tags
}

module "appservice" {
  source                        = "../../modules/appservice"
  plan_name                     = local.plan_name
  app_name                      = local.app_name
  plan_os_type                  = local.plan_os_type
  plan_sku_name                 = local.plan_sku_name
  node_version                  = local.node_version
  storage_container_name        = local.app_storage_container_name
  public_network_access_enabled = false
  resource_group_name           = data.terraform_remote_state.foundation.outputs.rg_name
  location                      = data.terraform_remote_state.foundation.outputs.location
  integration_subnet_id         = data.terraform_remote_state.network.outputs.subnet_ids["appservice-integration-subnet"]
  keyvault_name                 = local.keyvault_name
  storage_account_name          = module.storage.storage_account_name
  tags                          = local.tags
}

module "keyvault" {
  source                        = "../../modules/keyvault"
  keyvault_name                 = local.keyvault_name
  sku_name                      = local.keyvault_sku_name
  purge_protection_enabled      = local.keyvault_purge_protection
  public_network_access_enabled = true
  resource_group_name           = data.terraform_remote_state.foundation.outputs.rg_name
  location                      = data.terraform_remote_state.foundation.outputs.location
  db_connection_string          = module.sql.connection_string
  app_service_identity          = module.appservice.identity_principal_id
  tags                          = local.tags
}

# Grant App Service identity access to Key Vault
resource "azurerm_key_vault_access_policy" "appservice" {
  key_vault_id = module.keyvault.keyvault_id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = module.appservice.identity_principal_id

  secret_permissions = ["Get", "List"]
}

# Grant App Service identity access to Storage Account by rbac role assignment
resource "azurerm_role_assignment" "appservice_storage" {
  scope                = module.storage.storage_account_id
  role_definition_name = "Storage Blob Data Reader"
  principal_id         = module.appservice.identity_principal_id
}

# Private Endpoints
module "pe_appservice" {
  source               = "../../modules/private_endpoints"
  name                 = "pe-appservice"
  location             = data.terraform_remote_state.foundation.outputs.location
  resource_group_name  = data.terraform_remote_state.foundation.outputs.rg_name
  subnet_id            = data.terraform_remote_state.network.outputs.subnet_ids["private-endpoint-subnet"]
  resource_id          = module.appservice.app_id
  subresource_names    = ["sites"]
  private_dns_zone_ids = [data.terraform_remote_state.network.outputs.dns_zone_ids["privatelink.azurewebsites.net"]]
  tags                 = local.tags
}

module "pe_keyvault" {
  source               = "../../modules/private_endpoints"
  name                 = "pe-keyvault"
  location             = data.terraform_remote_state.foundation.outputs.location
  resource_group_name  = data.terraform_remote_state.foundation.outputs.rg_name
  subnet_id            = data.terraform_remote_state.network.outputs.subnet_ids["private-endpoint-subnet"]
  resource_id          = module.keyvault.keyvault_id
  subresource_names    = ["vault"]
  private_dns_zone_ids = [data.terraform_remote_state.network.outputs.dns_zone_ids["privatelink.vaultcore.azure.net"]]
  tags                 = local.tags
}

module "pe_storage" {
  source               = "../../modules/private_endpoints"
  name                 = "pe-storage"
  location             = data.terraform_remote_state.foundation.outputs.location
  resource_group_name  = data.terraform_remote_state.foundation.outputs.rg_name
  subnet_id            = data.terraform_remote_state.network.outputs.subnet_ids["private-endpoint-subnet"]
  resource_id          = module.storage.storage_account_id
  subresource_names    = ["blob"]
  private_dns_zone_ids = [data.terraform_remote_state.network.outputs.dns_zone_ids["privatelink.blob.core.windows.net"]]
  tags                 = local.tags
}

module "pe_sql" {
  source               = "../../modules/private_endpoints"
  name                 = "pe-sql"
  location             = data.terraform_remote_state.foundation.outputs.location
  resource_group_name  = data.terraform_remote_state.foundation.outputs.rg_name
  subnet_id            = data.terraform_remote_state.network.outputs.subnet_ids["private-endpoint-subnet"]
  resource_id          = module.sql.server_id
  subresource_names    = ["sqlServer"]
  private_dns_zone_ids = [data.terraform_remote_state.network.outputs.dns_zone_ids["privatelink.database.windows.net"]]
  tags                 = local.tags
}
