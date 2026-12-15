# =====================================================================
# data.tf: dois jeitos de ler o que outro projeto criou.
# =====================================================================

# Jeito 1: terraform_remote_state lê os OUTPUTS de outro projeto
# direto do state dele. Aqui o state é um arquivo local; no trabalho
# seria o backend azurerm (um blob num Storage Account).
# Funciona sem provider extra: o "terraform" é embutido.
data "terraform_remote_state" "base" {
  backend = "local"

  config = {
    path = "${path.module}/../infra_base/terraform.tfstate"
  }
}

# Jeito 2: um data source do provider lê o recurso em si (aqui, o
# arquivo; na AWS seria data "aws_s3_bucket", na Azure
# data "azurerm_storage_account"). O caminho vem do jeito 1.
data "local_file" "bucket" {
  filename = data.terraform_remote_state.base.outputs.caminho_do_bucket
}
