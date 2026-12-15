provider "aws" {
  region = var.region
}

# for_each: uma cópia por item de var.nomes_buckets
resource "aws_s3_bucket" "buckets" {
  for_each = var.nomes_buckets
  bucket   = lower("${each.key}-${local.nome_final_bucket}")
}
