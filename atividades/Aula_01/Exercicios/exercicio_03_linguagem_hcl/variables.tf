# =====================================================================
# variables.tf: BLOCO 3 da aula, `variable`.
# Um exemplo de cada TIPO da HCL. Tipo é o "conjunto de valores
# permitidos": se o valor não pertence ao conjunto, o Terraform recusa.
# =====================================================================

# Tipo primitivo: texto.
variable "projeto" {
  type        = string
  description = "Nome do projeto."
  default     = "hcl-estudo"
}

# Tipo primitivo: número (inteiro ou decimal, a HCL não separa).
variable "quantidade_de_ambientes" {
  type        = number
  description = "Quantos sufixos aleatórios gerar, um por ambiente."
  default     = 2

  validation {
    # Intervalo fechado [1, 5]: 1 <= x <= 5.
    condition     = var.quantidade_de_ambientes >= 1 && var.quantidade_de_ambientes <= 5
    error_message = "Use um número de 1 a 5."
  }
}

# Tipo primitivo: booleano (true ou false).
variable "incluir_data_criacao" {
  type        = bool
  description = "Se true, o relatório ganha uma linha extra."
  default     = false
}

# Coleção: lista ordenada de textos. Posições 0, 1, 2...
variable "ferramentas" {
  type        = list(string)
  description = "Ferramentas da nova arquitetura."
  default     = ["terraform", "dbt", "iceberg", "kafka"]
}

# Coleção: mapa chave → valor (como um dicionário Python).
variable "tags" {
  type        = map(string)
  description = "Etiquetas aplicadas ao relatório."
  default = {
    area = "dados"
    dono = "marton"
  }
}

# Estrutural: objeto com campos de tipos diferentes (como uma dataclass).
variable "responsavel" {
  type = object({
    nome  = string
    nivel = number
  })
  description = "Quem responde pelo projeto."
  default = {
    nome  = "Marton"
    nivel = 1
  }
}
