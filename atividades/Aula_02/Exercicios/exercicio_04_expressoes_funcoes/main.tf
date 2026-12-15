# =====================================================================
# locals: o BLOCO se chama "locals" (plural), mas o USO é "local."
# (singular): local.prefixo, nunca locals.prefixo.
# =====================================================================

locals {
  # Interpolação + funções de texto:
  # lower("Jornada-Viagens") = "jornada-viagens"
  prefixo = lower("${var.projeto}-${var.ambiente}")

  # Condicional (ternário):  condição ? se_verdadeiro : se_falso
  # Em produção, 2 réplicas; em dev, 1.
  replicas = var.ambiente == "prd" ? 2 : 1

  # Expressão for: TRANSFORMA uma coleção em outra. Não cria recurso.
  # Em notação de conjuntos: { upper(c) | c ∈ camadas }
  camadas_maiusculas = [for c in var.camadas : upper(c)]
}

# ---------------------------------------------------------------------
# count: N cópias IDENTIFICADAS POR POSIÇÃO (0, 1, 2...).
# ERRO DA AULA: com o mesmo nome nas duas cópias, o plan passa, mas na
# nuvem o apply falha, porque o segundo bucket colide com o primeiro.
# Por isso o nome leva "-${count.index}".
# ---------------------------------------------------------------------
resource "local_file" "replica" {
  count    = local.replicas
  filename = "${path.module}/saida/${local.prefixo}-replica-${count.index}.txt"
  content  = "Réplica ${count.index} de ${local.replicas}\n"
}

# ---------------------------------------------------------------------
# count sobre uma LISTA: cada camada vira uma cópia indexada pela posição.
# Funciona, mas tem uma armadilha (ver README): remover "silver" desloca
# "gold" da posição 2 para a 1, e o Terraform recria o que não mudou.
# ---------------------------------------------------------------------
resource "local_file" "camada_por_count" {
  count    = length(var.camadas)
  filename = "${path.module}/saida/count-${var.camadas[count.index]}.txt"
  content  = "Camada ${var.camadas[count.index]} (posição ${count.index})\n"
}

# ---------------------------------------------------------------------
# for_each: uma cópia POR CHAVE. toset() transforma a lista em conjunto
# (sem ordem, sem repetição). Cada cópia se chama pelo valor:
# local_file.camada_por_for_each["silver"]. Remover "silver" remove só
# ela; as outras nem são tocadas.
# ---------------------------------------------------------------------
resource "local_file" "camada_por_for_each" {
  for_each = toset(var.camadas)
  filename = "${path.module}/saida/for_each-${each.key}.txt"
  content  = "Camada ${each.key}\n"
}
