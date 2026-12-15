output "nome_do_bucket" {
  //Sintaxe: nome do container.nome do recurso.nome do atributo
  value = aws_s3_bucket.primeiro_bucket[*].bucket
}

output "bucket_existente" {
//arn significa Amazon Resource Name, que é um identificador único de recursos da AWS
// O "[*]" é usado para acessar todos os elementos de uma lista, retornando uma lista de ARNs dos buckets existentes    
  value = data.aws_s3_bucket.bucket_existente[*].arn
}

output "sufixo_escolhido"{
  value = local.sufixo
}