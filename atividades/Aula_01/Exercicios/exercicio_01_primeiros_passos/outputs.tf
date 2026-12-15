# =====================================================================
# outputs.tf: as SAÍDAS do módulo (como o `return` de uma função).
# Aparecem no fim do `terraform apply` e podem ser lidas por outros
# módulos. Boa prática: toda saída tem `description`.
# =====================================================================

output "nome_gerado" {
  description = "Nome final do recurso: prefixo + sufixo aleatório."
  value       = "${local.prefixo}-${random_pet.sufixo.id}"
}

output "arquivo_criado" {
  description = "Caminho do arquivo JSON gerado."
  value       = local_file.configuracao.filename
}
