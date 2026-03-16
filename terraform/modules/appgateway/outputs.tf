output "public_ip_address" { value = azurerm_public_ip.appgw.ip_address }
output "appgateway_id" { value = azurerm_application_gateway.this.id }
