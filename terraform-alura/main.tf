provider "aws" {
    region = var.region
}

resource "aws_s3_bucket" "primeiro_bucket" {
    count = length(local.ordinais)
    //Concatenando o nome do bucket com a região para garantir que seja único
    bucket = "${local.ordinais[count.index]}-${local.nome_final_bucket}"
}