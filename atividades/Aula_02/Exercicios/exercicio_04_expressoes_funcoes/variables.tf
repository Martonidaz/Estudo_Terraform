variable "projeto" {
  type        = string
  description = "Nome do projeto. Pode vir com maiúsculas: o código normaliza."
  default     = "Jornada-Viagens"
}

variable "ambiente" {
  type        = string
  description = "dev ou prd. Muda a quantidade de cópias pela condicional."
  default     = "dev"

  validation {
    condition     = contains(["dev", "prd"], var.ambiente)
    error_message = "Use dev ou prd."
  }
}

# Lista usada para comparar count e for_each. Experimente remover o item
# do meio ("silver") e rodar plan: o roteiro do README explica o que muda.
variable "camadas" {
  type        = list(string)
  description = "Camadas do lakehouse."
  default     = ["bronze", "silver", "gold"]
}
