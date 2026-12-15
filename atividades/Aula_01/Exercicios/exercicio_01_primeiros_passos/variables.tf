# =====================================================================
# variables.tf: as ENTRADAS do módulo (como parâmetros de uma função).
# Boa prática: toda variável tem `type` e `description`; quando faz
# sentido, também `validation` para recusar valores inválidos cedo.
# =====================================================================

variable "projeto" {
  # Tipo explícito: o Terraform recusa qualquer coisa que não seja texto.
  type        = string
  description = "Nome curto do projeto, usado como prefixo dos recursos."

  # Validação: regra que o valor precisa cumprir antes de qualquer plano.
  validation {
    # can(regex(...)) devolve true se o texto casar com a expressão
    # regular: só letras minúsculas, números e hífen, de 3 a 20 caracteres.
    condition     = can(regex("^[a-z0-9-]{3,20}$", var.projeto))
    error_message = "Use de 3 a 20 caracteres: letras minúsculas, números ou hífen."
  }
}

variable "ambiente" {
  type        = string
  description = "Ambiente de implantação: dev, hml (homologação) ou prd (produção)."
  default     = "dev" # valor usado quando ninguém informa outro

  validation {
    # contains(lista, valor) é true se o valor está na lista.
    # Isso é teste de pertinência a um conjunto: ambiente ∈ {dev, hml, prd}.
    condition     = contains(["dev", "hml", "prd"], var.ambiente)
    error_message = "O ambiente precisa ser dev, hml ou prd."
  }
}

variable "tags" {
  # map(string) = dicionário em que chaves e valores são textos.
  type        = map(string)
  description = "Etiquetas extras aplicadas a todos os recursos (ex.: centro de custo)."
  default     = {}
}
