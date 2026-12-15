locals {
  nome_final_bucket = lower("${var.bucket_name}-${var.region}")
  sufixo            = var.region == "us-east-2" ? "us" : "global"
}
