# Exercício 03: outputs e data source (Aula 02, parte 3)

Acompanha a parte *Outputs e Data Source*. Na aula, o mesmo código cria o bucket e depois o lê com um data source, o que serve para aprender a sintaxe mas não acontece na vida real. Aqui o exercício tem **dois projetos**, como numa empresa:

| Pasta | Papel | O que faz |
|---|---|---|
| `infra_base/` | Time de plataforma | Cria o "bucket" e publica nome e caminho em **outputs** |
| `consumidor/` | Seu time de dados | **Não cria** o bucket: lê o que o outro projeto criou com **data sources** |

O "bucket" é um arquivo local, para rodar sem nuvem e sem custo. A lógica é a mesma na AWS ou na Azure.

## Output versus data source

| | `output` | `data` |
|---|---|---|
| Direção | **Publica** um valor para fora do projeto | **Lê** algo de fora para dentro do projeto |
| Analogia | O `return` de uma função | Um `SELECT` num banco |
| Cria algo? | Não | Não |
| Exemplo aqui | `infra_base/outputs.tf` | `consumidor/data.tf` |

### Os dois jeitos de ler o que outro projeto criou (`consumidor/data.tf`)

1. **`terraform_remote_state`**: lê os **outputs** do outro projeto direto do state dele. Aqui o state é um arquivo local; na corretora seria o backend `azurerm`.
2. **Data source do provider** (`data "local_file"`; na nuvem, `data "aws_s3_bucket"` ou `data "azurerm_storage_account"`): consulta o recurso na própria plataforma.

O primeiro depende do outro time publicar outputs; o segundo só precisa saber o nome do recurso.

## Roteiro

```powershell
# 1. Plataforma cria e publica
cd infra_base
terraform init
terraform plan                          # veja "Changes to Outputs" com (known after apply)
terraform apply                         # no fim, a seção "Outputs:" mostra os valores
terraform output                        # lista todos os outputs, com aspas
terraform output -raw nome_do_bucket    # só o valor, sem aspas (bom para scripts)
terraform output -json                  # tudo em JSON (bom para outras ferramentas)

# 2. Seu time consome
cd ..\consumidor
terraform init
terraform apply                         # lê o state e o arquivo do outro projeto
Get-Content .\saida\relatorio.txt

# 3. Limpeza: destrua na ordem INVERSA (quem consome primeiro)
terraform destroy
cd ..\infra_base
terraform destroy
```

## O que observar

- **Passo 1, `(known after apply)`:** o nome depende do `random_id`, que só existe depois do `apply`. O plano não tem como saber o valor antes.
- **`-raw` versus sem `-raw`:** sem ele, `"dados-brutos-1a2b3c4d"` vem com aspas; com ele, sai o texto puro, pronto para usar em outro comando (`$nome = terraform output -raw nome_do_bucket`).
- **O erro da aula, a maiúscula no nome:** buckets S3 só aceitam minúsculas. Em `infra_base/main.tf`, o `lower()` garante isso, e o teste confere.
- **Erro comum, `Unsupported attribute`:** o endereço de um atributo é `data.<tipo>.<nome>.<atributo>`, com um ponto só depois do nome. Escrever `data.aws_s3_bucket.bucket_existente.bucket.arn` falha, porque `.bucket` já é um atributo (texto) e texto não tem `.arn`. O certo é `data.aws_s3_bucket.bucket_existente.arn`. Neste exercício, o equivalente é `data.local_file.bucket.content`.
- **A ordem do destroy importa:** se você destruir `infra_base` primeiro, o `consumidor` vai falhar no próximo `plan`, porque o arquivo que ele lê sumiu. Entre projetos, o Terraform não enxerga a dependência. Quem cuida da ordem é você.

## Testes sem depender do outro projeto

O teste do `consumidor` usa `override_data` (Terraform 1.7+), que substitui o resultado de um data source por valores fixos. Assim o consumidor é testado mesmo que o `infra_base` nunca tenha sido aplicado.

Verificado com Terraform 1.17.3: 1 teste em cada pasta, TFLint limpo, e o roteiro completo rodou de ponta a ponta. Precisei de um ajuste no caminho: o output usa `abspath()` para o `consumidor` achar o arquivo a partir de outra pasta.
