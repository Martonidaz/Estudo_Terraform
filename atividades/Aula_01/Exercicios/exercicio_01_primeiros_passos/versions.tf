# =====================================================================
# versions.tf: "contrato" de versões do projeto.
# Boa prática: sempre declarar QUAL Terraform e QUAIS providers (e em que
# versões) este código espera. Sem isso, o mesmo código pode se comportar
# diferente em máquinas diferentes, e reprodutibilidade é qualidade.
# =====================================================================

terraform {
  # Versão mínima da CLI do Terraform. O operador "~>" (pessimista)
  # significa: ">= 1.17 e < 2.0". Aceita correções e novidades
  # compatíveis, mas recusa uma versão 2.x que poderia quebrar o código.
  required_version = "~> 1.17"

  # Providers são PLUGINS: cada um sabe conversar com uma API (Azure, AWS,
  # Databricks...). Aqui usamos dois que funcionam SEM nuvem nenhuma,
  # para aprender o ciclo do Terraform sem custo e sem risco.
  required_providers {
    # "local" cria e lê arquivos no seu próprio computador.
    local = {
      source  = "hashicorp/local" # endereço no Terraform Registry: <dono>/<nome>
      version = "~> 2.9"          # >= 2.9 e < 3.0
    }
    # "random" gera valores aleatórios (nomes, senhas, IDs) e os GUARDA no
    # state, ou seja, o valor só muda se você pedir.
    random = {
      source  = "hashicorp/random"
      version = "~> 3.9"
    }
  }
}
