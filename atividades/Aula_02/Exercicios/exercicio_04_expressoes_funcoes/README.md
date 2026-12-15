# Exercício 04: expressões e funções (Aula 02, parte 4)

Acompanha a parte *Expressões e Funções*: interpolação, funções de texto, `terraform console`, `locals`, condicional, `count` e a diferença entre `count`, `for_each` e `for`. Roda sem nuvem.

## Onde cada conceito da aula está no código

| Conceito | Exemplo | Arquivo |
|---|---|---|
| Interpolação | `"${var.projeto}-${var.ambiente}"` | `main.tf` (locals) |
| Funções de texto | `lower`, `upper`, `length`, `join`, `replace` | `main.tf`, `outputs.tf` |
| `locals` | bloco **`locals`** (plural), uso **`local.prefixo`** (singular) | `main.tf` |
| Condicional | `var.ambiente == "prd" ? 2 : 1` | `main.tf` |
| `count` e `count.index` | `local_file.replica` | `main.tf` |
| Splat `[*]` e índice `[0]` | `local_file.replica[*].filename`, `[0]` | `outputs.tf` |
| `for_each` | `local_file.camada_por_for_each` | `main.tf` |
| Expressão `for` | `[for c in var.camadas : upper(c)]` | `main.tf` |

## count, for_each e for: qual usar

| | `count` | `for_each` | `for` |
|---|---|---|---|
| O que é | Meta-argumento de recurso | Meta-argumento de recurso | Expressão |
| Cria recursos? | Sim, N cópias | Sim, uma por chave | **Não**, só transforma coleções |
| Cada cópia se chama | `recurso[0]`, `recurso[1]` (posição) | `recurso["silver"]` (chave) | (não se aplica) |
| Quando usar | Quantidade simples, cópias iguais ("quero 2 réplicas") | Coleção de coisas **diferentes** (camadas, usuários, buckets) | Montar listas e mapas para outputs e argumentos |

### A armadilha do count, provada

Com `count` sobre uma lista, a identidade de cada cópia é a **posição**. Remova o item do meio e tudo depois dele muda de posição:

```powershell
terraform init
terraform apply -auto-approve
terraform plan -var 'camadas=["bronze","gold"]'
```

Resultado real (Terraform 1.17.3):

| Recurso | O que o plano faz | Por quê |
|---|---|---|
| `camada_por_count[1]` | **substitui** (era silver, vira gold) | gold mudou da posição 2 para a 1 |
| `camada_por_count[2]` | **destrói** | a posição 2 deixou de existir |
| `camada_por_for_each["silver"]` | destrói | só silver saiu |
| `camada_por_for_each["gold"]` | **nada** | a chave "gold" continua igual |

Com `count`, remover um item mexeu em dois recursos, e o gold foi recriado sem ter mudado. Na nuvem, recriar um bucket ou banco por engano pode apagar dados. Por isso, **para coleções, prefira `for_each`**.

## Dois pontos em que seguir a aula ao pé da letra dá erro

1. **`count = 2` com o mesmo nome nas duas cópias:** o `plan` passa, mas o `apply` falha na nuvem, porque o segundo bucket tenta usar um nome que já existe. A correção é pôr `-${count.index}` no nome, como em `local_file.replica`. O teste `dev_tem_uma_replica_e_prd_tem_duas` confere, com `distinct()`, que os nomes não se repetem.
2. **`[*]` onde se espera um valor só:** `recurso[*].atributo` devolve uma **lista**. Um argumento que espera **um** texto, como o nome do bucket no data source, recusa a lista. Use `[0]` para pegar a primeira cópia (ver `output "primeira_replica"`).

E um detalhe: `length("WS")` é **2**, não 3. `length` conta caracteres de um texto ou itens de uma lista.

## Treine no terraform console

```powershell
terraform console
> lower("Jornada-Viagens")
> length("WS")
> join("-", ["a", "b", "c"])
> replace("jornada viagens", " ", "-")
> [for c in var.camadas : upper(c)]
> var.ambiente == "prd" ? 2 : 1
> toset(["b", "a", "b"])
> exit
```

O último mostra que `toset` remove repetidos e ordena: é um **conjunto** no sentido matemático.

## Limpeza

```powershell
terraform destroy -auto-approve
```

Verificado com Terraform 1.17.3: 4 de 4 testes, TFLint limpo, e a tabela da armadilha do count foi copiada do plano real.
