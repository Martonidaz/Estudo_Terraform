# =====================================================================
# outputs.tf: BLOCO 4 da aula, `output`.
# Na nuvem, é por aqui que sai o ID de um recurso ou um IP público para
# ser usado em outro lugar.
# =====================================================================

output "sufixos" {
  description = "Um sufixo hexadecimal por ambiente (lista)."
  value       = random_id.sufixo[*].hex
}

output "total_de_ferramentas" {
  # length() devolve o tamanho de uma lista: |ferramentas|.
  description = "Quantidade de ferramentas listadas."
  value       = length(var.ferramentas)
}

output "caminho_do_relatorio" {
  description = "Onde o relatório foi gravado."
  value       = local_file.relatorio.filename
}
