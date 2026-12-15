# =====================================================================
# main.tf: o equivalente Azure do bucket S3.
# Na Azure, todo recurso mora dentro de um GRUPO DE RECURSOS (resource
# group), então são dois recursos onde a AWS tinha um. O "bucket" da
# Azure é um container dentro de uma Storage Account.
# =====================================================================

locals {
  tags = merge(var.tags, {
    projeto    = var.projeto
    gerenciado = "terraform"
  })
}

resource "random_id" "sufixo" {
  byte_length = 4 # 8 dígitos hexadecimais, como na pasta aws
}

# Grupo de recursos: a "pasta" que agrupa tudo. Apagar o grupo apaga o
# que está dentro, por isso o nome deixa claro de quem ele é.
resource "azurerm_resource_group" "estudo" {
  name     = "rg-${var.projeto}-${random_id.sufixo.hex}"
  location = var.localizacao
  tags     = local.tags
}

# Storage Account: nome único no MUNDO, 3 a 24 caracteres, só minúsculas
# e números. Por isso não dá para usar hífen como no S3.
resource "azurerm_storage_account" "dados" {
  name                     = "st${var.projeto}${random_id.sufixo.hex}"
  resource_group_name      = azurerm_resource_group.estudo.name
  location                 = azurerm_resource_group.estudo.location
  account_tier             = "Standard" # disco comum (o mais barato)
  account_replication_type = "LRS"      # 3 cópias no mesmo datacenter

  # Segurança mínima:
  min_tls_version                 = "TLS1_2" # recusa criptografia antiga
  allow_nested_items_to_be_public = false    # nenhum container público

  tags = local.tags
}

# Container: o equivalente ao bucket, onde os arquivos ficam.
resource "azurerm_storage_container" "primeiro" {
  name                  = "primeiro-container"
  storage_account_id    = azurerm_storage_account.dados.id
  container_access_type = "private"
}
