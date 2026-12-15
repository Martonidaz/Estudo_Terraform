output "nome_do_bucket" {
  description = "Nome global do bucket criado."
  value       = aws_s3_bucket.primeiro_bucket.bucket
}

output "arn_do_bucket" {
  # ARN = Amazon Resource Name, o "endereço completo" do recurso na AWS.
  description = "ARN do bucket."
  value       = aws_s3_bucket.primeiro_bucket.arn
}
