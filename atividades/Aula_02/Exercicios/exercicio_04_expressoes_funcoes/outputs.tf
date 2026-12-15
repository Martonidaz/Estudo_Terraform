output "prefixo" {
  description = "Resultado de lower() sobre a interpolação."
  value       = local.prefixo
}

output "arquivos_das_replicas" {
  # Splat [*]: pega o atributo de TODAS as cópias de um count -> lista.
  description = "Caminhos de todas as réplicas."
  value       = local_file.replica[*].filename
}

output "primeira_replica" {
  # [0]: só a primeira cópia. A aula usa [*] num lugar que espera UM
  # valor (o data source), e isso dá erro de tipo: lista ≠ texto.
  description = "Caminho da primeira réplica."
  value       = local_file.replica[0].filename
}

output "camadas_por_for_each" {
  # Com for_each não existe [*]: usa-se uma expressão for sobre o mapa.
  description = "Mapa camada -> arquivo."
  value       = { for k, arq in local_file.camada_por_for_each : k => arq.filename }
}

output "camadas_maiusculas" {
  description = "Resultado da expressão for."
  value       = local.camadas_maiusculas
}

output "exemplos_de_funcoes" {
  description = "Funções da aula aplicadas a valores fixos."
  value = {
    length_ws = length("WS")                         # 2: são 2 caracteres
    join      = join("-", ["a", "b", "c"])           # "a-b-c"
    replace   = replace("jornada viagens", " ", "-") # "jornada-viagens"
    upper     = upper("terraform")                   # "TERRAFORM"
  }
}
