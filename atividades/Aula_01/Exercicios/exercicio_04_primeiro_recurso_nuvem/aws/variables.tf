# O curso usa sa-east-1 (São Paulo). Contas novas do plano gratuito da
# AWS (2026) ficam presas a UMA região, e usar outra dá AccessDenied por
# SCP. Por isso o padrão aqui é us-east-2 (Ohio). Troque pela região da
# SUA conta. Detalhes: Aula_01/Solucao_de_Problemas/parte_1.4_aws_cli_e_regiao.md
variable "regiao" {
  type        = string
  description = "Região da AWS em que a sua conta pode criar recursos."
  default     = "us-east-2"

  validation {
    # Formato de região da AWS: letras-letras-número, ex.: us-east-1.
    condition     = can(regex("^[a-z]{2}-[a-z]+-[0-9]$", var.regiao))
    error_message = "Use o código de uma região da AWS, como us-east-2."
  }
}

variable "projeto" {
  type        = string
  description = "Prefixo do bucket. Só minúsculas, números e hífen (regra do S3)."
  default     = "curso-alura"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,40}$", var.projeto))
    error_message = "Use de 3 a 40 caracteres: minúsculas, números ou hífen."
  }
}
