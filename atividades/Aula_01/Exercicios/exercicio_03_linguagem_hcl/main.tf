# =====================================================================
# main.tf: BLOCO 2 da aula (`resource`), mais três blocos que a aula não
# mostra: `data`, `locals` e expressões.
#
# REGRA DA AULA: "chaves abrem um bloco, igual é um argumento".
# EXCEÇÃO IMPORTANTE: `tags = { ... }` tem "=" antes das chaves. Isso NÃO
# é um bloco: é um ARGUMENTO cujo VALOR é um mapa. Bloco não tem "=".
# =====================================================================

# --- data: LÊ algo que já existe, sem criar nem gerenciar. ----------
# Anatomia: data "<tipo>" "<nome>" { argumentos }
data "local_file" "equipe" {
  filename = "${path.module}/entrada/equipe.txt"
}

# --- locals: valores derivados, calculados uma vez. ------------------
locals {
  # trimspace() remove espaços e a quebra de linha das pontas.
  equipe = trimspace(data.local_file.equipe.content)

  # Expressão `for` sobre uma lista: aplica upper() a cada item.
  # Matemática: é a notação de conjunto { upper(f) | f ∈ ferramentas }.
  ferramentas_maiusculas = [for f in var.ferramentas : upper(f)]

  # `for` sobre um mapa, gerando textos "chave=valor".
  tags_em_texto = [for chave, valor in var.tags : "${chave}=${valor}"]

  # Condicional (operador ternário):  condição ? se_verdadeiro : se_falso
  linha_extra = var.incluir_data_criacao ? "Gerado com data de criação ativada" : ""
}

# --- resource com `count`: cria N cópias do mesmo recurso. ----------
# Cada cópia tem um índice: random_id.sufixo[0], random_id.sufixo[1]...
resource "random_id" "sufixo" {
  count       = var.quantidade_de_ambientes
  byte_length = 2 # 2 bytes = 16 bits = 4 dígitos hexadecimais
}

# --- resource comum: anatomia  resource "<tipo>" "<nome>" { ... } ---
resource "local_file" "relatorio" {
  filename = "${path.module}/saida/relatorio.txt"

  # join(separador, lista) cola os itens de uma lista num texto.
  # random_id.sufixo[*].hex é a expressão "splat": pega o atributo .hex de
  # TODAS as cópias de uma vez e devolve uma lista.
  content = join("\n", compact([
    "Projeto: ${var.projeto}",
    "Equipe: ${local.equipe}",
    "Responsável: ${var.responsavel.nome} (nível ${var.responsavel.nivel})",
    "Ferramentas: ${join(", ", local.ferramentas_maiusculas)}",
    "Tags: ${join(", ", local.tags_em_texto)}",
    "Sufixos: ${join(", ", random_id.sufixo[*].hex)}",
    local.linha_extra, # compact() remove textos vazios da lista
  ]))
}
