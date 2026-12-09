# DW Formula 1 – Proyecto Final (modalidad individual)

Terraform crea la infraestructura; Data Factory se construye a mano (ver la guía).

| Recurso | Nombre |
|---|---|
| Grupo de recursos | gr-ucb-formula1 |
| Storage Account (capa RAW) | stf1raw<sufijo>, contenedor `raw/formula1/` con los 14 CSV |
| Servidor SQL / base | sql-ucb-formula1-<sufijo> / dw_formula_1 (esquemas bronze, silver, gold) |
| Data Factory | adf-ucb-formula1-<sufijo> |

## Ejecutar
```powershell
cd terraform
copy terraform.tfvars.example terraform.tfvars   # y completar
terraform init
terraform apply
```
`terraform.tfvars` y `*.tfstate` tienen credenciales: están en `.gitignore`.
