# =====================================================================
# outputs.tf: o "contrato público" deste projeto. Quem consome não
# precisa saber COMO o bucket foi criado, só ler estes valores.
# =====================================================================

output "nome_do_bucket" {
  description = "Nome do bucket criado. Use com: terraform output -raw nome_do_bucket"
  value       = local.nome_do_bucket
}

output "caminho_do_bucket" {
  # abspath() transforma o caminho relativo ("./saida/...") em absoluto,
  # para que OUTRO projeto, rodando em outra pasta, encontre o arquivo.
  description = "Caminho absoluto do 'bucket' (arquivo)."
  value       = abspath(local_file.bucket.filename)
}

output "id_do_conteudo" {
  # Só é conhecido DEPOIS do apply: no plan aparece "(known after apply)".
  description = "Hash SHA-1 do conteúdo, calculado pelo provider na criação."
  value       = local_file.bucket.id
}
