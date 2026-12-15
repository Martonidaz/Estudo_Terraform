# =====================================================================
# main.tf: grava num arquivo os valores que VENCERAM a disputa de
# precedência, para você ver de onde cada um veio.
# =====================================================================

resource "local_file" "valores_efetivos" {
  filename = "${path.module}/saida/valores.txt"

  # O token não entra no arquivo de propósito: só o tamanho dele.
  # length() de um valor sensível continua sensível, e nonsensitive()
  # tira a marca quando temos certeza de que o resultado não revela nada.
  content = <<-TEXTO
    regiao   = ${var.regiao}
    ambiente = ${var.ambiente}
    token    = (${nonsensitive(length(var.token_api))} caracteres, valor oculto)
  TEXTO
}
