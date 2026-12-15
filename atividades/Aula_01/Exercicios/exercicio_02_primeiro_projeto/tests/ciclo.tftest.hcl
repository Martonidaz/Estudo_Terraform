# =====================================================================
# Testa o ciclo completo: apply de verdade (num state temporário que o
# próprio `terraform test` cria e destrói no final).
# =====================================================================

# Teste 1: com o valor padrão, o arquivo recebe o texto + quebra de linha.
run "cria_com_valor_padrao" {
  command = apply # aplica de verdade; o teste destrói tudo ao terminar

  assert {
    condition     = local_file.ola.content == "Olá, Terraform!\n"
    error_message = "O conteúdo deveria ser o valor padrão seguido de quebra de linha."
  }
}

# Teste 2: um valor diferente gera um hash diferente.
run "mensagem_nova_muda_o_hash" {
  command = apply

  variables {
    mensagem = "Outra mensagem"
  }

  assert {
    # run.cria_com_valor_padrao.conteudo_sha256 lê a SAÍDA do teste anterior.
    condition     = output.conteudo_sha256 != run.cria_com_valor_padrao.conteudo_sha256
    error_message = "Mensagens diferentes deveriam ter hashes diferentes."
  }
}

# Teste 3: a validação recusa texto vazio.
run "recusa_mensagem_vazia" {
  command = plan

  variables {
    mensagem = ""
  }

  expect_failures = [var.mensagem]
}
