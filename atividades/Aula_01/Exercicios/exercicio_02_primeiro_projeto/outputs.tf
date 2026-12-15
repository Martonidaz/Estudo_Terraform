# =====================================================================
# outputs.tf
# =====================================================================

output "arquivo" {
  description = "Caminho do arquivo criado."
  value       = local_file.ola.filename
}

output "conteudo_sha256" {
  # O provider calcula o hash SHA-256 do conteúdo. Hash = "impressão
  # digital" do texto: qualquer mudança, por menor que seja, gera outro valor.
  description = "Hash SHA-256 do conteúdo, para conferir se o arquivo mudou."
  value       = local_file.ola.content_sha256
}
