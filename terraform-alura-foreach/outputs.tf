output "nome_do_bucket" {
  description = "Mapa: item => nome real do bucket"
  value       = { for chave, b in aws_s3_bucket.buckets : chave => b.bucket }
}

output "bucket_existente" {
  description = "Mapa: item => ARN lido pelo data source"
  value       = { for chave, d in data.aws_s3_bucket.existentes : chave => d.arn }
}

output "sufixo_escolhido" {
  value = local.sufixo
}
