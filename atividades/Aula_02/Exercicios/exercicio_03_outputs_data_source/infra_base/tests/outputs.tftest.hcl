run "nome_so_tem_minusculas" {
  command = apply

  assert {
    condition     = can(regex("^dados-brutos-[0-9a-f]{8}$", output.nome_do_bucket))
    error_message = "O nome deveria ter só minúsculas, números e hífen."
  }
}
