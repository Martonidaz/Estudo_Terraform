variables {
  projeto = "Jornada-Viagens"
  camadas = ["bronze", "silver", "gold"]
}

run "lower_normaliza_o_prefixo" {
  command = plan

  assert {
    condition     = local.prefixo == "jornada-viagens-dev"
    error_message = "lower() deveria deixar tudo em minúsculas."
  }
}

run "dev_tem_uma_replica_e_prd_tem_duas" {
  command = apply

  variables {
    ambiente = "prd"
  }

  assert {
    condition     = length(local_file.replica) == 2
    error_message = "Em prd deveriam existir 2 réplicas."
  }

  assert {
    # distinct() remove repetidos: se o tamanho não mudou, não há colisão.
    condition     = length(distinct(local_file.replica[*].filename)) == 2
    error_message = "Cada réplica precisa de um nome diferente (count.index)."
  }
}

run "for_each_usa_o_nome_como_chave" {
  command = apply

  variables {
    ambiente = "dev"
  }

  assert {
    condition     = keys(output.camadas_por_for_each) == ["bronze", "gold", "silver"]
    error_message = "for_each deveria ter uma chave por camada (em ordem alfabética)."
  }
}

run "funcoes_da_aula" {
  command = plan

  variables {
    ambiente = "dev"
  }

  assert {
    condition     = output.exemplos_de_funcoes.length_ws == 2
    error_message = "length(\"WS\") é 2."
  }

  assert {
    condition     = output.exemplos_de_funcoes.replace == "jornada-viagens"
    error_message = "replace() deveria trocar o espaço por hífen."
  }
}
