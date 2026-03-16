resource "azurerm_private_endpoint" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.subnet_id
  tags                = var.tags
  
  # kết nối private endpoint với resource qua subresource
  private_service_connection {
    name                           = "${var.name}-psc"
    private_connection_resource_id = var.resource_id
    subresource_names              = var.subresource_names
    is_manual_connection           = false
  }

  # để private endpoint tự động tạo record trong private DNS zone
  private_dns_zone_group {
    name                 = "${var.name}-dns-group"
    private_dns_zone_ids = var.private_dns_zone_ids
  }
}