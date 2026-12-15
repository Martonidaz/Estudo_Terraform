output "nome_do_bucket" {
  //O nome do bucket que foi criado será exibido como saída
  value = { for key, b in aws_s3_bucket.primeiro_bucket : key => b.bucket }
}

output "bucket_existente" {
  value = { for key, d in data.aws_s3_bucket.bucket_existente : key => d.arn }
}

output "sufixo_escolhido" {
  value = local.sufixo
}