# Exercício 01: trabalhando com variáveis (Aula 02, parte 1)

Acompanha a parte *Trabalhando com variáveis*. A aula cria o `variables.tf` com `type`, `description` e `default` e usa `var.region` no provider. Aqui praticamos isso sem nuvem e respondemos à pergunta que mais confunde: **quando o mesmo valor é informado em dois lugares, qual vence?**

## O bloco variable completo

| Propriedade | Na aula? | O que faz | Em `variables.tf` |
|---|---|---|---|
| `type` | Sim | Restringe os valores aceitos | todas |
| `description` | Sim | Documenta para quem usa o módulo | todas |
| `default` | Sim | Valor usado se ninguém informar. **Sem default, a variável é obrigatória** | `regiao` tem, `ambiente` não |
| `validation` | Não | Regra que o valor precisa cumprir | `regiao`, `ambiente` |
| `sensitive` | Não | Esconde o valor na tela (`(sensitive value)`) | `token_api` |
| `nullable` | Não | `false` recusa `null` explícito | `ambiente` |

O nome da variável é livre: a aula usa `region`, aqui usamos `regiao`. O que importa é usar o mesmo nome no bloco `variable "regiao"` e na referência `var.regiao`.

## Precedência: quem vence

O Terraform lê os valores em camadas. **Cada camada sobrescreve a anterior**, então a última da lista vence:

| Ordem | De onde vem o valor | Exemplo no PowerShell |
|---|---|---|
| 1 (mais fraca) | `default` no `variables.tf` | (nada a fazer) |
| 2 | Variável de ambiente `TF_VAR_<nome>` | `$env:TF_VAR_regiao = "eu-west-1"` |
| 3 | Arquivo `terraform.tfvars` | `regiao = "us-west-2"` |
| 4 | Arquivo `terraform.tfvars.json` | `{"regiao": "..."}` |
| 5 | Arquivos `*.auto.tfvars`, em ordem alfabética | `z.auto.tfvars` |
| 6 (mais forte) | `-var` e `-var-file` na linha de comando, na ordem em que aparecem | `-var "regiao=sa-east-1"` |

Se nenhuma camada informa uma variável **sem default**, o Terraform pergunta no terminal. Em CI, use `-input=false` para que ele falhe em vez de ficar esperando.

## Roteiro: prove a tabela você mesmo

Dentro desta pasta, no PowerShell. Em cada passo, o comando `terraform output` mostra quem venceu.

```powershell
terraform init
terraform test                                    # 4 testes

# Passo 1: só o default (ambiente é obrigatória, então vai por -var)
terraform apply -auto-approve -var "ambiente=dev"
terraform output                                  # regiao = us-east-2 (default)

# Passo 2: variável de ambiente vence o default
$env:TF_VAR_regiao = "eu-west-1"
$env:TF_VAR_ambiente = "dev"
terraform apply -auto-approve
terraform output                                  # regiao = eu-west-1

# Passo 3: terraform.tfvars vence a variável de ambiente
Copy-Item terraform.tfvars.example terraform.tfvars
terraform apply -auto-approve
terraform output                                  # regiao = us-west-2, ambiente = hml

# Passo 4: *.auto.tfvars vence o terraform.tfvars
Set-Content z.auto.tfvars 'regiao = "ap-south-1"'
terraform apply -auto-approve
terraform output                                  # regiao = ap-south-1

# Passo 5: -var vence tudo
terraform apply -auto-approve -var "regiao=sa-east-1"
terraform output                                  # regiao = sa-east-1

# Passo 6: o segredo some da tela, mas NÃO do state
terraform output                                  # token = <sensitive>
terraform output token                            # pedindo pelo NOME, o valor aparece!
Select-String '"token"' -Context 0,2 terraform.tfstate   # aparece em texto puro!

# Limpeza
terraform destroy -auto-approve
Remove-Item Env:TF_VAR_regiao, Env:TF_VAR_ambiente
Remove-Item terraform.tfvars, z.auto.tfvars
```

## Variação da parte 2: conferir só com `plan`

A parte 2 (*Variáveis na prática*) faz o mesmo experimento sem `apply`, lendo o resultado no plano. Funciona aqui também, porque o plano mostra os outputs que seriam gerados:

```powershell
terraform plan -var "ambiente=dev" | Select-String "regiao_efetiva"
$env:TF_VAR_regiao = "eu-west-1"
terraform plan -var "ambiente=dev" | Select-String "regiao_efetiva"
terraform plan -var "ambiente=dev" -var "regiao=sa-east-1" | Select-String "regiao_efetiva"
Remove-Item Env:TF_VAR_regiao
```

A vantagem é não criar nada. Na nuvem de verdade, é assim que se testa uma mudança de variável antes de aplicar.

## O que observar

- **Passos 1 a 5:** cada camada nova vence a anterior, exatamente na ordem da tabela. Rodei este roteiro num Linux e os resultados foram `us-east-2`, `eu-west-1`, `us-west-2`, `ap-south-1` e `sa-east-1`, nessa ordem.
- **Passo 6, a lição mais importante:** `sensitive = true` esconde o valor na listagem geral e nos logs, mas não é cofre. Quem pede o output pelo nome vê o valor, e o `terraform.tfstate` guarda tudo em texto puro. É por isso que o state vai para um backend remoto com criptografia e acesso restrito, e nunca para o Git (a Atividade 1 do `slide_atividades_aula_1.pptx`).
- **Onde colocar segredos:** nunca em `.tf` nem em `.tfvars` versionado. Use variável de ambiente (`$env:TF_VAR_token_api`) ou, no trabalho, um cofre como o Azure Key Vault. O `.gitignore` da raiz já ignora `*.tfvars`, inclusive `*.auto.tfvars`.

Verificado com Terraform 1.17.3: 4 de 4 testes, TFLint sem apontamentos e a ordem de precedência confirmada passo a passo.
