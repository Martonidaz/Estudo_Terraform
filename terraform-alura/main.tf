provider "aws" {
    region = var.region
}

resource "aws_s3_bucket" "primeiro_bucket" {
    //Concatenando o nome do bucket com a região para garantir que seja único
    bucket = lower("${var.bucket_name}-${var.region}")
}