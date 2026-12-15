# =====================================================================
# versions.tf: só o provider "local". Expressões e funções são da
# LINGUAGEM, valem igual em qualquer nuvem.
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
