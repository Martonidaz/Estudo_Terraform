# =====================================================================
# Testes das regras de variáveis. Os valores ficam fixos aqui para que um
# terraform.tfvars criado no roteiro não mude o resultado.
# =====================================================================

variables {
  regiao   = "us-east-2"
  ambiente = "dev"
}

run "valores_chegam_aos_outputs" {
  command = apply

  assert {
    condition     = output.regiao_efetiva == "us-east-2" && output.ambiente_efetivo == "dev"
    error_message = "Os outputs deveriam repetir os valores informados."
  }
}

run "arquivo_nao_revela_o_token" {
  command = apply

  variables {
    token_api = "segredo-super-secreto"
  }

  assert {
    # strcontains(texto, trecho) = o trecho aparece no texto?
    condition     = !strcontains(local_file.valores_efetivos.content, "segredo-super-secreto")
    error_message = "O arquivo não pode conter o token."
  }
}

run "regiao_invalida_e_recusada" {
  command = plan

  variables {
    regiao = "Sao Paulo"
  }

  expect_failures = [var.regiao]
}

run "ambiente_invalido_e_recusado" {
  command = plan

  variables {
    ambiente = "producao"
  }

  expect_failures = [var.ambiente]
}
