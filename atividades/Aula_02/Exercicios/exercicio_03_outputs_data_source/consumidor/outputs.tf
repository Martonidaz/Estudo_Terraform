output "bucket_consumido" {
  description = "Nome do bucket lido do projeto infra_base."
  value       = data.terraform_remote_state.base.outputs.nome_do_bucket
}
