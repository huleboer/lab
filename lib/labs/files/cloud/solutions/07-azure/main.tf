# The same idea as in 06-aws, in Azure's words: everything lives in a resource group
resource "azurerm_resource_group" "main" {
  name     = "rg-course"
  location = var.location
  tags     = { course = "cloud" }
}

resource "azurerm_virtual_network" "main" {
  name                = "vnet-main"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  address_space       = ["10.30.0.0/16"]
}

resource "azurerm_subnet" "all" {
  for_each             = { web = 0, data = 10 }
  name                 = "snet-${each.key}"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = [cidrsubnet("10.30.0.0/16", 8, each.value)]
}

resource "azurerm_network_security_group" "web" {
  name                = "nsg-web"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  security_rule {
    name                       = "http"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "web" {
  subnet_id                 = azurerm_subnet.all["web"].id
  network_security_group_id = azurerm_network_security_group.web.id
}

resource "azurerm_user_assigned_identity" "web" {
  name                = "id-web"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
}

resource "azurerm_role_assignment" "web_reads" {
  scope                = azurerm_resource_group.main.id
  role_definition_name = "Reader"
  principal_id         = azurerm_user_assigned_identity.web.principal_id
}

output "subnets" {
  value = { for k, s in azurerm_subnet.all : s.name => s.address_prefixes[0] }
}
