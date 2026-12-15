locals {
    nome_final_bucket = lower("${var.bucket_name}-${var.region}")
    sufixo = var.region == "us-east-2" ? "us" : "global"
    ordinais = [for item in ["primeiro", "segundo"] 
                : lower(item) ]
}