variable "projeto" {
  type        = string
  description = "Nome curto do projeto. Só minúsculas e números (regra da Storage Account)."
  default     = "cursoalura"

  validation {
    # Storage Account aceita SÓ minúsculas e números, sem hífen.
    # 10 caracteres + "st" + 8 do sufixo = 20, dentro do limite de 24.
    condition     = can(regex("^[a-z0-9]{3,10}$", var.projeto))
    error_message = "Use de 3 a 10 caracteres: só letras minúsculas e números."
  }
}

variable "localizacao" {
  type        = string
  description = "Região da Azure. brazilsouth = São Paulo."
  default     = "brazilsouth"
}

variable "tags" {
  type        = map(string)
  description = "Etiquetas extras."
  default     = {}
}
