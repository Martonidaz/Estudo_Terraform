# Um recurso NOSSO que depende do que o outro projeto criou.
resource "local_file" "relatorio" {
  filename = "${path.module}/saida/relatorio.txt"
  content  = <<-TEXTO
    Bucket consumido: ${data.terraform_remote_state.base.outputs.nome_do_bucket}
    Conteúdo lido:    ${trimspace(data.local_file.bucket.content)}
  TEXTO
}
