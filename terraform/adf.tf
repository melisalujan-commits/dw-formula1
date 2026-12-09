# ===========================================================================
# AZURE DATA FACTORY (vacío): los servicios vinculados, datasets, dataflows y
# pipelines se construyen a mano en ADF Studio siguiendo la guía.
# ===========================================================================
resource "azurerm_data_factory" "adf" {
  name                = "adf-ucb-formula1-${var.sufijo}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
}

output "sql_server" {
  value = azurerm_mssql_server.sql.fully_qualified_domain_name
}

output "data_factory" {
  value = azurerm_data_factory.adf.name
}

output "storage_account" {
  value = azurerm_storage_account.raw.name
}
