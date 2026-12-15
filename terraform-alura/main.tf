provider "aws" {
    region = var.region
}

resource "aws_s3_bucket" "primeiro_bucket" {
    count = 2
    //Concatenando o nome do bucket com a região para garantir que seja único
    bucket = upper(local.nome_final_bucket)
}