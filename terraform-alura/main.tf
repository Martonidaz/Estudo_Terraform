provider "aws" {
  region = var.region
}

resource "aws_s3_bucket" "primeiro_bucket" {
  for_each = var.bucket_set
  //Concatenando o nome do bucket com a região para garantir que seja único
  bucket = "${each.key}-${local.nome_final_bucket}"
}