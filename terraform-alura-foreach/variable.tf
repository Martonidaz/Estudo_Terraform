variable "region" {
  description = "Região onde os buckets serão criados"
  type        = string
  default     = "us-east-2"
}

variable "bucket_name" {
  description = "Nome base do bucket S3 (minúsculas)"
  type        = string
}

variable "nomes_buckets" {
  description = "Prefixo de cada bucket; um bucket é criado por item"
  type        = set(string)
  default     = ["primeiro", "segundo"]
}
