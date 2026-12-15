# =====================================================================
# Testes que conferem cada conceito da aula.
# =====================================================================

# Valores fixos para TODOS os testes. Eles têm prioridade sobre um
# terraform.tfvars que você tenha criado na pasta, então os testes dão o
# mesmo resultado não importa com o que você esteja experimentando.
variables {
  quantidade_de_ambientes = 2
  incluir_data_criacao    = false
  ferramentas             = ["terraform", "dbt", "iceberg", "kafka"]
}

run "count_cria_um_sufixo_por_ambiente" {
  command = apply

  variables {
    quantidade_de_ambientes = 3
  }

  assert {
    condition     = length(output.sufixos) == 3
    error_message = "Deveriam existir 3 sufixos."
  }
}

run "data_le_o_arquivo_de_entrada" {
  command = plan

  assert {
    condition     = local.equipe == "Engenharia de Dados"
    error_message = "O bloco data deveria ler o nome da equipe."
  }
}

run "for_converte_para_maiusculas" {
  command = plan

  assert {
    condition     = local.ferramentas_maiusculas == ["TERRAFORM", "DBT", "ICEBERG", "KAFKA"]
    error_message = "A expressão for deveria converter tudo para maiúsculas."
  }
}

run "condicional_desligada_nao_gera_linha" {
  command = plan

  assert {
    condition     = local.linha_extra == ""
    error_message = "Com incluir_data_criacao = false, a linha extra deveria ser vazia."
  }
}

run "valor_fora_do_intervalo_e_recusado" {
  command = plan

  variables {
    quantidade_de_ambientes = 9 # fora do intervalo [1, 5]
  }

  expect_failures = [var.quantidade_de_ambientes]
}
