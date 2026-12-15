# Exercício 03: a linguagem HCL (Aula 01, parte 3)

Acompanha a aula *HashiCorp Configuration Language*. O objetivo é reconhecer, em código que roda de verdade, cada peça da sintaxe: blocos, rótulos, argumentos, tipos e expressões.

## A anatomia de um bloco

```hcl
resource "local_file" "relatorio" {     # bloco "tipo" "nome" {
  filename = "saida/relatorio.txt"      #   argumento = valor
}                                       # }
```

| Peça | No exemplo | Quem define |
|---|---|---|
| Tipo de bloco | `resource` | A linguagem (palavra reservada) |
| 1º rótulo | `local_file` | O provider: `local_file` só existe porque o provider `local` o oferece |
| 2º rótulo | `relatorio` | Você. É o nome interno, usado só dentro do código |
| Argumento | `filename = ...` | O provider documenta quais existem e quais são obrigatórios |
| Endereço | `local_file.relatorio` | Tipo + nome. É assim que outros blocos se referem a ele |

## Os blocos: os 4 da aula e os 4 que ela não mostra

| Bloco | Na aula? | Para que serve | Arquivo deste exercício |
|---|---|---|---|
| `provider` | Sim | Configura a conexão com a plataforma | `providers.tf` |
| `resource` | Sim | Algo que o Terraform **cria e gerencia** | `main.tf` |
| `variable` | Sim | Entrada (parâmetro) | `variables.tf` |
| `output` | Sim | Saída (retorno) | `outputs.tf` |
| `terraform` | Não | Versões exigidas e backend do state | `versions.tf` |
| `data` | Não | Algo que já existe e só é **lido** | `main.tf` |
| `locals` | Não | Valores derivados internos | `main.tf` |
| `module` | Não | Reutiliza outra pasta de código | aulas futuras |

## Correções e complementos à aula

1. **"Chaves = bloco, igual = argumento" tem uma exceção.** `tags = { area = "dados" }` tem chaves, mas é um **argumento** cujo valor é um mapa. O que define um bloco é a **ausência** do `=` antes das chaves: `features {}` é bloco, `tags = {}` é argumento.
2. **Azure: `features {}` não é argumento, é um bloco aninhado obrigatório.** E desde a versão 4.0 do provider `azurerm`, o `subscription_id` também é obrigatório ([suporte da HashiCorp](https://support.hashicorp.com/hc/en-us/articles/40621007246099-Required-subscription-id-Error-in-Terraform-with-AzureRM)). Veja o exemplo comentado em `providers.tf`.
3. **O nome interno (2º rótulo) segue convenção.** O guia de estilo oficial pede `snake_case` (`meu_bucket`, nunca `meuBucket` ou `meu-bucket`) e que o nome não repita o tipo.

## Tipos da HCL (ver `variables.tf`)

| Tipo | Exemplo | Analogia em Python |
|---|---|---|
| `string` | `"hcl-estudo"` | `str` |
| `number` | `2` ou `2.5` | `int` e `float` juntos |
| `bool` | `true` | `bool` |
| `list(string)` | `["terraform", "dbt"]` | `list[str]` |
| `map(string)` | `{ area = "dados" }` | `dict[str, str]` |
| `object({...})` | `{ nome = "Marton", nivel = 1 }` | `dataclass` |

## Expressões (ver `main.tf`)

| Expressão | Exemplo | O que faz |
|---|---|---|
| Interpolação | `"Projeto: ${var.projeto}"` | Insere um valor dentro de um texto |
| `for` | `[for f in var.ferramentas : upper(f)]` | Transforma cada item, como uma *list comprehension* |
| Condicional | `cond ? a : b` | Escolhe entre dois valores |
| `count` | `count = 3` | Cria N cópias de um recurso, com índices 0, 1, 2 |
| Splat | `random_id.sufixo[*].hex` | Pega um atributo de todas as cópias |
| Funções | `join`, `upper`, `length`, `trimspace`, `compact` | Biblioteca embutida; não existe função definida pelo usuário |

## Roteiro

```powershell
terraform init
terraform test                                   # 5 testes, um por conceito
Copy-Item terraform.tfvars.example terraform.tfvars
terraform plan                                   # veja os 3 random_id + o arquivo
terraform apply
Get-Content .\saida\relatorio.txt
terraform console                                # REPL da HCL! Experimente:
#   > var.ferramentas
#   > [for f in var.ferramentas : length(f)]
#   > var.incluir_data_criacao ? "sim" : "não"
#   > exit
terraform destroy
```

O `terraform console` é o melhor lugar para treinar expressões: ele avalia qualquer coisa com as variáveis do projeto, como o modo interativo do Python.

Rodei tudo isso num Linux com Terraform 1.17.3 antes de entregar: 5 de 5 testes passaram, o TFLint não apontou nada e o relatório saiu com as 7 linhas esperadas.
