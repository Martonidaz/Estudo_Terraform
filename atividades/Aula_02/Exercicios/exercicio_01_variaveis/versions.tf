# =====================================================================
# versions.tf: só o provider "local". Esta parte trata de VARIÁVEIS, e
# variáveis funcionam igual em qualquer provider. Sem nuvem, sem custo.
# =====================================================================

terraform {
  required_version = "~> 1.17"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.9"
    }
  }
}
