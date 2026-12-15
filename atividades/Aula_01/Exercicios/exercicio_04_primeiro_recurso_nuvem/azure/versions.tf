# =====================================================================
# versions.tf: a mesma ideia da pasta aws, com o provider da Azure, que é
# o que você vai usar no trabalho.
# =====================================================================

terraform {
  required_version = "~> 1.17"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.9"
    }
  }
}
