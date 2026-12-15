# =====================================================================
# override_data (Terraform 1.7+): substitui o resultado de um data source
# no teste. Assim o consumidor é testado SEM depender do state real do
# infra_base existir.
# =====================================================================

override_data {
  target = data.terraform_remote_state.base
  values = {
    outputs = {
      nome_do_bucket    = "dados-brutos-0000abcd"
      caminho_do_bucket = "qualquer/caminho.txt"
    }
  }
}

override_data {
  target = data.local_file.bucket
  values = {
    content = "Conteúdo de teste\n"
  }
}

run "relatorio_usa_os_dados_do_outro_projeto" {
  command = apply

  assert {
    condition     = output.bucket_consumido == "dados-brutos-0000abcd"
    error_message = "O output deveria vir do state do infra_base."
  }

  assert {
    condition     = strcontains(local_file.relatorio.content, "Conteúdo de teste")
    error_message = "O relatório deveria incluir o conteúdo lido pelo data source."
  }
}
