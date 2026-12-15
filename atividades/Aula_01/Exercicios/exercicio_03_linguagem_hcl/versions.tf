# =====================================================================
# versions.tf: bloco `terraform`, o "bloco zero". A aula não o conta entre
# os quatro principais, mas todo projeto deveria ter um.
# =====================================================================

terraform {
  required_version = "~> 1.17"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.9"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.9"
    }
  }
}
