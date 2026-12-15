# =====================================================================
# providers.tf
# Sem credenciais no código. O provider usa o login do Azure CLI
# (`az login`) e lê a assinatura da variável de ambiente
# ARM_SUBSCRIPTION_ID, que você define no terminal (veja o README).
# =====================================================================

provider "azurerm" {
  # Bloco aninhado obrigatório no azurerm, mesmo vazio (aula de HCL).
  features {}
}
