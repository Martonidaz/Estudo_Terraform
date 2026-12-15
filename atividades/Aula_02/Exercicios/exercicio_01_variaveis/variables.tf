# =====================================================================
# variables.tf: as três propriedades da aula (type, description, default)
# e mais três que ela não mostra (validation, sensitive, nullable).
# =====================================================================

# A mesma variável da aula. Na pasta aws do exercício 04 da Aula 01 ela alimenta o
# provider:  provider "aws" { region = var.regiao }
variable "regiao" {
  type        = string                          # 1. tipo: só aceita texto
  description = "Região da nuvem dos recursos." # 2. documentação
  default     = "us-east-2"                     # 3. valor se ninguém informar

  # 4. validation: regra que o valor precisa cumprir.
  validation {
    condition     = can(regex("^[a-z]{2}-[a-z]+-[0-9]$", var.regiao))
    error_message = "Use o código de uma região da AWS, como us-east-2."
  }
}

# Variável SEM default = OBRIGATÓRIA. Se ninguém informar, o Terraform
# pergunta no terminal (ou falha, em CI com -input=false).
variable "ambiente" {
  type        = string
  description = "dev, hml ou prd. Obrigatória: não tem default."

  # nullable = false: recusa o valor null explícito. É o padrão mais seguro.
  nullable = false

  validation {
    condition     = contains(["dev", "hml", "prd"], var.ambiente)
    error_message = "O ambiente precisa ser dev, hml ou prd."
  }
}

# 5. sensitive: o Terraform esconde o valor na tela, mostrando
# (sensitive value) no plan e no apply.
# ATENÇÃO: ele continua gravado em TEXTO PURO no terraform.tfstate.
# sensitive protege a TELA e os logs, não o arquivo de state.
variable "token_api" {
  type        = string
  description = "Exemplo de segredo. Informe por variável de ambiente, nunca em arquivo versionado."
  default     = "token-de-exemplo"
  sensitive   = true
}
