# Sufixo aleatório para o "bucket" (aqui, um arquivo que faz o papel dele).
resource "random_id" "sufixo" {
  byte_length = 4
}

# Nome SÓ em minúsculas: o erro da aula foi uma maiúscula no nome do
# bucket, que o S3 recusa. lower() garante isso mesmo se alguém errar.
locals {
  nome_do_bucket = lower("dados-brutos-${random_id.sufixo.hex}")
}

resource "local_file" "bucket" {
  filename = "${path.module}/saida/${local.nome_do_bucket}.txt"
  content  = "Este arquivo simula o bucket ${local.nome_do_bucket}.\n"
}
