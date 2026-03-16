locals {
  tags = {
    environment = "lab"
    project     = "lab-azure"
  }

  resource_group_name = "rg-lab-azure"
  location            = "japanwest"
}
