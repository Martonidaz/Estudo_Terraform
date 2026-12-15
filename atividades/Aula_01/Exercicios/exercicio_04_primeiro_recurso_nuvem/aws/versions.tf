# =====================================================================
# versions.tf: agora com o provider da AWS, como no curso.
# =====================================================================

terraform {
  required_version = "~> 1.17"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75" # >= 6.75 e < 7.0
    }
    # random gera o sufixo que torna o nome do bucket único no mundo.
    random = {
      source  = "hashicorp/random"
      version = "~> 3.9"
    }
  }
}
