# =====================================================================
# main.tf: os RECURSOS, isto é, o "estado desejado" do mundo.
# Terraform é DECLARATIVO: você descreve COMO o mundo deve ficar, e ele
# calcula sozinho QUAIS passos levam do estado atual ao desejado.
# =====================================================================

# `locals` são valores calculados uma vez e reutilizados (como constantes
# derivadas). Evitam repetir a mesma expressão em vários lugares.
locals {
  # Convenção de nomes única para tudo: <projeto>-<ambiente>.
  prefixo = "${var.projeto}-${var.ambiente}"

  # merge() junta dois mapas; em chave repetida, vence o da DIREITA.
  # Então as tags obrigatórias abaixo não podem ser sobrescritas.
  tags_padrao = merge(var.tags, {
    projeto    = var.projeto
    ambiente   = var.ambiente
    gerenciado = "terraform" # deixa claro que ninguém deve mexer à mão
  })
}

# Um recurso tem a forma: resource "<TIPO>" "<NOME_LOCAL>" { ... }
# O TIPO vem do provider (random_pet); o NOME_LOCAL é só para referência
# dentro do código. Endereço completo: random_pet.sufixo
resource "random_pet" "sufixo" {
  length = 2 # duas palavras, ex.: "happy-panda"

  # `keepers`: se algum valor aqui mudar, o Terraform gera um NOVO nome.
  # Senão, o nome fica guardado no state e se mantém estável.
  keepers = {
    prefixo = local.prefixo
  }
}

# Este recurso REFERENCIA random_pet.sufixo.id. Essa referência cria uma
# ARESTA no grafo de dependências: o Terraform sabe que precisa criar o
# random_pet ANTES do arquivo. Você não escreve a ordem; ela é deduzida.
resource "local_file" "configuracao" {
  # path.module = pasta deste módulo. Evita caminhos absolutos frágeis.
  filename = "${path.module}/saida/${local.prefixo}.json"

  # jsonencode() converte um objeto do Terraform em texto JSON.
  content = jsonencode({
    nome = "${local.prefixo}-${random_pet.sufixo.id}"
    tags = local.tags_padrao
  })

  # Permissões do arquivo no estilo Unix (no Windows são ignoradas).
  file_permission = "0644"
}
