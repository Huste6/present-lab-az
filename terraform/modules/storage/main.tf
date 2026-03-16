resource "azurerm_storage_account" "this" {
  name                     = var.storage_account_name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = var.account_tier
  account_replication_type = var.account_replication_type 

  public_network_access_enabled   = var.public_network_access_enabled
  allow_nested_items_to_be_public = false # ngăn container public nếu storage account private
  tags                            = var.tags
}

resource "azurerm_storage_container" "photos" {
  name                  = "photos"
  storage_account_id    = azurerm_storage_account.this.id
  container_access_type = var.container_access_type
}
