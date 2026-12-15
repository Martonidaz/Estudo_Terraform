# =====================================================================
# Testes nativos do Terraform (comando `terraform test`, desde a v1.6).
# Cada bloco `run` executa um plan ou apply e confere afirmações (assert).
# É o equivalente ao pytest para infraestrutura.
# =====================================================================

# Valores usados por todos os testes deste arquivo.
variables {
  projeto  = "teste-tf"
  ambiente = "dev"
}

# Teste 1: só PLANEJA (não cria nada) e confere a convenção de nomes.
run "nome_segue_a_convencao" {
  command = plan

  assert {
    # startswith(texto, prefixo) verifica o começo do texto.
    condition     = startswith(local_file.configuracao.filename, "${path.module}/saida/teste-tf-dev")
    error_message = "O arquivo deveria seguir o padrão <projeto>-<ambiente>."
  }
}

# Teste 2: garante que a validação recusa um ambiente inválido.
run "recusa_ambiente_invalido" {
  command = plan

  variables {
    ambiente = "producao" # inválido de propósito
  }

  # Dizemos que ESPERAMOS a falha na validação desta variável.
  expect_failures = [var.ambiente]
}
