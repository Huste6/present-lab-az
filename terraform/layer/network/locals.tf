locals {
  tags = {
    environment = "lab"
    project     = "lab-azure"
  }

  vnet_name     = "vnet-lab-azure"
  address_space = ["10.0.0.0/16"]

  private_dns_zones = [
    "privatelink.azurewebsites.net",
    "privatelink.vaultcore.azure.net",
    "privatelink.blob.core.windows.net",
    "privatelink.database.windows.net"
  ]

  # Subnet configurations
  subnets = {
    "app-gw-subnet" = {
      address_prefix = "10.0.1.0/24"
    }
    "appservice-integration-subnet" = {
      address_prefix = "10.0.2.0/24"
      delegation = {
        name                    = "app-service-delegation"
        service_delegation_name = "Microsoft.Web/serverFarms"
        actions                 = ["Microsoft.Network/virtualNetworks/subnets/action"]
      }
    }
    "private-endpoint-subnet" = {
      address_prefix = "10.0.3.0/24"
    }
  }
}
