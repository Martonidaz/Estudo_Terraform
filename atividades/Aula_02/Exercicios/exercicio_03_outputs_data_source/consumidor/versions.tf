# =====================================================================
# consumidor: o "seu time de dados". NÃO cria o bucket: só LÊ o que o
# projeto infra_base criou, usando data sources.
# Este é o uso real de data source, diferente da aula, onde o código lê
# o bucket que ele mesmo criou (o que é só didático).
# =====================================================================

terraform {
  required_version = "~> 1.17"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.9"
    }
  }
}
