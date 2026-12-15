# =====================================================================
# providers.tf
# REPARE: nenhuma credencial aqui. Chave de acesso NUNCA vai no código.
# O provider descobre as credenciais sozinho, nesta ordem (entre outras):
# variáveis de ambiente AWS_*, depois o perfil do ~/.aws/config, que é o
# que o `aws configure` ou o `aws configure sso` gravam.
# =====================================================================

provider "aws" {
  region = var.regiao

  # default_tags: etiquetas aplicadas a TODOS os recursos deste provider.
  # Etiquetas são o que permite saber, na fatura, quem gerou cada custo.
  default_tags {
    tags = {
      projeto    = var.projeto
      gerenciado = "terraform"
    }
  }
}
