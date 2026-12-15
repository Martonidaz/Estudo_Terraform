# =====================================================================
# Testes SEM conta na AWS: `mock_provider` (Terraform 1.7+) troca o
# provider real por um falso, que devolve valores inventados. Assim
# testamos a NOSSA lógica (nomes, regras) sem custo e sem credenciais.
# =====================================================================

mock_provider "aws" {}

variables {
  projeto = "curso-alura"
}

run "nome_tem_prefixo_e_sufixo_hexadecimal" {
  command = apply

  assert {
    # ^ início, [0-9a-f]{8} oito dígitos hexadecimais, $ fim.
    condition     = can(regex("^curso-alura-[0-9a-f]{8}$", aws_s3_bucket.primeiro_bucket.bucket))
    error_message = "O nome deveria ser <projeto>-<8 dígitos hexadecimais>."
  }
}

run "acesso_publico_bloqueado" {
  command = apply

  assert {
    condition = alltrue([
      aws_s3_bucket_public_access_block.primeiro_bucket.block_public_acls,
      aws_s3_bucket_public_access_block.primeiro_bucket.block_public_policy,
      aws_s3_bucket_public_access_block.primeiro_bucket.ignore_public_acls,
      aws_s3_bucket_public_access_block.primeiro_bucket.restrict_public_buckets,
    ])
    error_message = "Todas as quatro proteções de acesso público devem estar ligadas."
  }
}

run "recusa_nome_com_maiuscula_ou_underline" {
  command = plan

  variables {
    projeto = "Curso_Alura"
  }

  expect_failures = [var.projeto]
}
