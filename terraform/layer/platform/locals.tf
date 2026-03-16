locals {
  tags = {
    environment = "lab"
    project     = "lab-azure"
  }

  # SQL Server configuration
  sql_server_name   = "sql-lab-azure-je-${random_string.naming_suffix.result}"
  sql_database_name = "userdb"
  sql_version       = "12.0"
  sql_sku_name      = "Basic"
  sql_location      = "japaneast"

  # Storage configuration
  storage_account_name        = "stlabazure${random_string.naming_suffix.result}"
  storage_account_tier        = "Standard"
  storage_account_replication = "LRS"
  storage_container_access    = "private"

  # App Service configuration
  plan_name                  = "plan-lab-azure"
  app_name                   = "app-lab-azure-${random_string.naming_suffix.result}"
  plan_os_type               = "Linux"
  plan_sku_name              = "B1"
  node_version               = "20-lts"
  app_storage_container_name = "photos"

  # Key Vault configuration
  keyvault_name             = "kv-lab-azure-001"
  keyvault_sku_name         = "standard"
  keyvault_purge_protection = false
}
