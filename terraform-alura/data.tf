data "aws_s3_bucket" "bucket_existente" {
  // O count é usado para criar múltiplos recursos com base em uma lista ou número. 
  // Neste caso, ele cria dois buckets S3.
  count = 2
  // O "count.index" é uma variável especial que representa o índice atual do recurso sendo criado.
  // Ele é usado para acessar elementos específicos de uma lista ou array.
  bucket = aws_s3_bucket.primeiro_bucket[count.index].bucket
}
