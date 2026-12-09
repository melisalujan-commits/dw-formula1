terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100"
    }
  }
}

# Las credenciales NO se escriben aquí: se cargan desde terraform.tfvars
# (ese archivo está en .gitignore y nunca se sube a GitHub).
provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
  client_id       = var.client_id
  client_secret   = var.client_secret
  tenant_id       = var.tenant_id
}

locals {
  # Incrementar para volver a crear las tablas (los scripts SQL eliminan y recrean bronze y silver).
  dw_seed_version = "1"

  # Archivos que se copian de RAW a Bronze (solo los necesarios para el modelo individual).
  archivos_bronze = ["circuits", "races", "drivers", "constructors", "status", "results", "pit_stops"]

  dw_sql_scripts = ["1_bronze.sql", "2_silver.sql", "3_gold.sql"]
}

# ---------------------------------------------------------------------------
# 1. Grupo de recursos
# ---------------------------------------------------------------------------
resource "azurerm_resource_group" "rg" {
  name     = "gr-ucb-formula1"
  location = var.location
}

# ---------------------------------------------------------------------------
# 2. Capa RAW: Storage Account + contenedor "raw" con los 14 CSV originales
# ---------------------------------------------------------------------------
resource "azurerm_storage_account" "raw" {
  name                            = "stf1raw${var.sufijo}"
  resource_group_name             = azurerm_resource_group.rg.name
  location                        = azurerm_resource_group.rg.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
}

resource "azurerm_storage_container" "raw" {
  name                  = "raw"
  storage_account_name  = azurerm_storage_account.raw.name
  container_access_type = "private"
}

resource "azurerm_storage_blob" "csv" {
  for_each               = fileset("${path.module}/data", "*.csv")
  name                   = "formula1/${each.value}"
  storage_account_name   = azurerm_storage_account.raw.name
  storage_container_name = azurerm_storage_container.raw.name
  type                   = "Block"
  source                 = "${path.module}/data/${each.value}"
  content_type           = "text/csv"
}

# ---------------------------------------------------------------------------
# 3. Azure SQL: servidor + base dw_formula_1 (bronze, silver, gold)
# ---------------------------------------------------------------------------
resource "azurerm_mssql_server" "sql" {
  name                         = "sql-ucb-formula1-${var.sufijo}"
  resource_group_name          = azurerm_resource_group.rg.name
  location                     = azurerm_resource_group.rg.location
  version                      = "12.0"
  administrator_login          = var.sql_admin_login
  administrator_login_password = var.sql_admin_password
  minimum_tls_version          = "1.2"
}

# Acceso para sqlcmd desde tu computadora (como en los proyectos anteriores).
resource "azurerm_mssql_firewall_rule" "allow_all" {
  name             = "AllowAllIPv4"
  server_id        = azurerm_mssql_server.sql.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "255.255.255.255"
}

# Acceso para los servicios de Azure (Data Factory).
resource "azurerm_mssql_firewall_rule" "allow_azure" {
  name             = "AllowAzureServices"
  server_id        = azurerm_mssql_server.sql.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}

resource "azurerm_mssql_database" "dw" {
  name                        = "dw_formula_1"
  server_id                   = azurerm_mssql_server.sql.id
  collation                   = "SQL_Latin1_General_CP1_CI_AS"
  sku_name                    = "GP_S_Gen5_1"
  max_size_gb                 = 32
  min_capacity                = 0.5
  auto_pause_delay_in_minutes = 60
}

# Crea los esquemas y tablas de bronze, silver y gold con sqlcmd (Windows / PowerShell).
resource "terraform_data" "dw_schema" {
  triggers_replace = [
    azurerm_mssql_database.dw.id,
    local.dw_seed_version,
    [for s in local.dw_sql_scripts : filemd5("${path.module}/sql/${s}")],
  ]

  depends_on = [azurerm_mssql_firewall_rule.allow_all]

  provisioner "local-exec" {
    interpreter = ["PowerShell", "-NoProfile", "-NonInteractive", "-Command"]

    environment = {
      SQL_SERVER      = azurerm_mssql_server.sql.fully_qualified_domain_name
      SQL_DATABASE    = azurerm_mssql_database.dw.name
      SQL_USER        = azurerm_mssql_server.sql.administrator_login
      SQLCMDPASSWORD  = var.sql_admin_password
      SQL_SCRIPT_DIR  = abspath("${path.module}/sql")
      SQL_SCRIPT_LIST = join(";", local.dw_sql_scripts)
    }

    command = <<-POWERSHELL
      $ErrorActionPreference = "Stop"
      $sqlcmdCommand = Get-Command sqlcmd -ErrorAction SilentlyContinue | Select-Object -First 1
      $sqlcmd = if ($sqlcmdCommand) { $sqlcmdCommand.Source } elseif (Test-Path -LiteralPath "C:\Program Files\SqlCmd\sqlcmd.exe") { "C:\Program Files\SqlCmd\sqlcmd.exe" } else { throw "Instale sqlcmd antes de ejecutar Terraform." }
      $commonArgs = @("-S", $env:SQL_SERVER, "-d", $env:SQL_DATABASE, "-U", $env:SQL_USER, "-b", "-r", "1", "-l", "30")

      $connected = $false
      for ($attempt = 1; $attempt -le 12; $attempt++) {
        & $sqlcmd @commonArgs -Q "SET NOCOUNT ON; SELECT 1;" *> $null
        if ($LASTEXITCODE -eq 0) { $connected = $true; break }
        Start-Sleep -Seconds 10
      }
      if (-not $connected) { throw "No se pudo conectar a dw_formula_1." }

      foreach ($scriptName in $env:SQL_SCRIPT_LIST.Split(";")) {
        $scriptPath = Join-Path $env:SQL_SCRIPT_DIR $scriptName
        Write-Host "Ejecutando $scriptName en $env:SQL_DATABASE"
        & $sqlcmd @commonArgs -i $scriptPath
        if ($LASTEXITCODE -ne 0) { throw "Fallo $scriptName (codigo $LASTEXITCODE)." }
      }
    POWERSHELL
  }
}
