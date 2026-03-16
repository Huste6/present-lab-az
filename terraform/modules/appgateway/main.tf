resource "azurerm_public_ip" "appgw" {
  name                = "${var.name}-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

locals {
  backend_address_pool_name = "appservice-backend-pool"
  frontend_port_name        = "http-80"
  frontend_ip_config_name   = "public-frontend"
  http_setting_name         = "appservice-http-settings"
  listener_name             = "http-listener"
  request_routing_rule_name = "routing-rule"
  probe_name                = "appservice-health-probe"
}

resource "azurerm_application_gateway" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  sku {
    name     = var.sku_name
    tier     = var.sku_tier
    capacity = var.sku_capacity
  }

  gateway_ip_configuration {
    name      = "gateway-ip-config"
    subnet_id = var.subnet_id
  }

  frontend_port {
    name = local.frontend_port_name
    port = var.frontend_port
  }

  frontend_ip_configuration {
    name                 = local.frontend_ip_config_name
    public_ip_address_id = azurerm_public_ip.appgw.id
  }

  # Backend = App Service private endpoint IP
  backend_address_pool {
    name  = local.backend_address_pool_name
    fqdns = [var.app_service_hostname]
  }

  probe {
    name                                      = local.probe_name
    protocol                                  = var.probe_protocol
    host                                      = var.app_service_hostname
    path                                      = var.probe_path
    interval                                  = var.probe_interval
    timeout                                   = var.probe_timeout
    unhealthy_threshold                       = var.probe_unhealthy_threshold
    pick_host_name_from_backend_http_settings = false
  }

  backend_http_settings {
    name                                = local.http_setting_name
    cookie_based_affinity               = "Disabled"
    port                                = var.backend_http_port
    protocol                            = var.backend_http_protocol
    request_timeout                     = var.backend_http_timeout
    pick_host_name_from_backend_address = true
    probe_name                          = local.probe_name
  }

  http_listener {
    name                           = local.listener_name
    frontend_ip_configuration_name = local.frontend_ip_config_name
    frontend_port_name             = local.frontend_port_name
    protocol                       = "Http"
  }

  request_routing_rule {
    name                       = local.request_routing_rule_name
    rule_type                  = "Basic"
    http_listener_name         = local.listener_name
    backend_address_pool_name  = local.backend_address_pool_name
    backend_http_settings_name = local.http_setting_name
    priority                   = var.request_routing_priority
  }
}
