# =====================================================================
# Configuração do TFLint, um "linter" para Terraform.
# Linter = programa que lê o código SEM executá-lo e aponta erros e más
# práticas (como o flake8/ruff fazem em Python).
# =====================================================================

config {
  # Analisa também as chamadas a módulos locais (pasta modulos/).
  call_module_type = "local"
}

# Regras genéricas de Terraform, mantidas pela equipe do TFLint.
plugin "terraform" {
  enabled = true
  # "recommended" liga as regras que a própria comunidade recomenda:
  # variáveis sem tipo, providers sem versão, declarações não usadas etc.
  preset = "recommended"
}

# Quando formos para a Azure, basta descomentar este bloco. Ele valida,
# por exemplo, se um tipo de máquina virtual existe de fato.
# plugin "azurerm" {
#   enabled = true
#   version = "0.33.0"
#   source  = "github.com/terraform-linters/tflint-ruleset-azurerm"
# }
