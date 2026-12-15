output "regiao_efetiva" {
  description = "Valor de regiao que venceu a precedência."
  value       = var.regiao
}

output "ambiente_efetivo" {
  description = "Valor de ambiente que venceu a precedência."
  value       = var.ambiente
}

# Um output que usa valor sensível PRECISA ser marcado sensitive = true,
# senão o Terraform recusa com erro. É uma proteção contra vazamento.
output "token" {
  description = "O segredo, que aparece como (sensitive value)."
  value       = var.token_api
  sensitive   = true
}
