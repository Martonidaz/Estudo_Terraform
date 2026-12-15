# =====================================================================
# infra_base: o "time de plataforma". Cria um recurso e PUBLICA dados
# sobre ele em outputs, para que outros projetos possam consumir.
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
