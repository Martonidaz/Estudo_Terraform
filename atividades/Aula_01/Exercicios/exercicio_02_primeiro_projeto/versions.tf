# =====================================================================
# versions.tf: o mesmo contrato do exercício 01.
# No curso, o primeiro projeto tem só um main.tf vazio. Aqui já começamos
# fixando versões, porque um projeto sem isso pode quebrar no dia em que
# sair uma versão nova do Terraform ou do provider.
# =====================================================================

terraform {
  # ">= 1.17 e < 2.0". O curso foi gravado com a 1.14.7; você tem a 1.17.3.
  required_version = "~> 1.17"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.9"
    }
  }
}
