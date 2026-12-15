# =====================================================================
# variables.tf: uma única entrada, para enxergar o plano mudar quando o
# valor muda.
# =====================================================================

variable "mensagem" {
  type        = string
  description = "Texto gravado no arquivo. Mude o valor para ver o plano propor uma substituição."
  default     = "Olá, Terraform!"

  validation {
    # length() conta os caracteres. Recusamos texto vazio.
    condition     = length(var.mensagem) > 0
    error_message = "A mensagem não pode ser vazia."
  }
}
