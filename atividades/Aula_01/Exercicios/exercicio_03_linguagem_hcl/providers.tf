# =====================================================================
# providers.tf: BLOCO 1 da aula, `provider`.
# Anatomia:   provider "<nome>" { argumento = valor }
# Um projeto pode ter VÁRIOS blocos provider (é isso que o torna
# multinuvem). Aqui são dois, e nenhum precisa de configuração.
# =====================================================================

provider "local" {}

provider "random" {}

# ---------------------------------------------------------------------
# Como seria na Azure (comentado, porque precisa de uma assinatura real).
# Repare nas duas exigências do provider azurerm:
#
# provider "azurerm" {
#   features {}                       # BLOCO aninhado, obrigatório (sem "=")
#   subscription_id = var.assinatura  # ARGUMENTO, obrigatório desde a v4.0
# }
#
# E na AWS, como no curso:
#
# provider "aws" {
#   region = "sa-east-1"              # ARGUMENTO: nome = valor
# }
# ---------------------------------------------------------------------
