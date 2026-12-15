data "aws_s3_bucket" "bucket_existente" {
  //for_each significa que o recurso será criado para cada elemento do conjunto de buckets existentes
  for_each = aws_s3_bucket.primeiro_bucket
  //bucket é o nome do bucket que será criado, e each.value.bucket é o valor do bucket que está sendo iterado no conjunto de buckets existentes
  bucket = each.value.bucket
}
