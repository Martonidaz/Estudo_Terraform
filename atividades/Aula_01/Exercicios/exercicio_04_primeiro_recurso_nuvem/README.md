# Exercício 04: o primeiro recurso na nuvem (Aula 01, parte 4)

Acompanha a aula *Criando Recursos Básicos*. É o mesmo exercício em duas versões:

| Pasta | Nuvem | Cria | Para quê |
|---|---|---|---|
| `aws/` | AWS, como no curso | Bucket S3 + bloqueio de acesso público | Seguir a aula |
| `azure/` | Azure, como no trabalho | Grupo de recursos + Storage Account + container | Treinar o que você vai usar |

As duas têm testes que rodam **sem conta e sem custo**, com um provider falso (`mock_provider`). O `verificar-ambiente.ps1` roda esses testes. Só o `apply` de verdade precisa de credenciais.

## Correções e complementos à aula

| Na aula | O problema | A boa prática |
|---|---|---|
| Usuário IAM com **AdministratorAccess** | Se a chave vazar, o atacante controla a conta inteira | **Menor privilégio**: dar só o que o código precisa. Para este exercício, permissões de S3 bastam |
| **Chave de acesso fixa** (`aws configure`) | Chave de longa duração é a credencial mais vazada da AWS. A própria console avisa e sugere alternativas | **Credenciais temporárias**: `aws configure sso` com o IAM Identity Center. A chave expira sozinha |
| Inventar um nome único ("alura-1-...-1") | Pode colidir com o de outra pessoa no mundo | Sufixo aleatório com `random_id` (16^8 ≈ 4,3 bilhões de combinações) |
| Só o bucket | Proteções dependem do padrão da AWS | Bloqueio de acesso público **declarado no código**, e `force_destroy = false` |
| Sem etiquetas | Ninguém sabe de quem é o custo na fatura | `default_tags` no provider |
| `terraform show` como curiosidade | É mais que curiosidade | É a forma de ler o state sem abrir o JSON, e de ler um plano salvo (`terraform show tfplan`) |

**Regra de ouro:** nenhuma credencial aparece em arquivo `.tf`. Os providers leem as credenciais do ambiente (login do CLI ou variáveis de ambiente).

## Testar sem nuvem (sempre funciona)

```powershell
cd aws        # ou: cd azure
terraform init   # na primeira vez baixa o provider: ~180 MB (aws) ou ~55 MB (azurerm)
terraform test   # 3 testes, com provider falso
```

## Versão Azure, com a nuvem de verdade

> Use uma assinatura de **estudo ou sandbox**, nunca a de produção da corretora. Se você só tem acesso à da empresa, peça ao time de plataforma uma assinatura ou grupo de recursos de teste.

```powershell
winget install --exact --id Microsoft.AzureCLI     # 1. instala o Azure CLI (uma vez)
az login                                           # 2. abre o navegador para login
az account show --query "{nome:name, id:id}"       # 3. confere QUAL assinatura está ativa
$env:ARM_SUBSCRIPTION_ID = (az account show --query id -o tsv)   # 4. informa a assinatura ao Terraform
cd azure
terraform init
terraform plan -out=tfplan                         # 5. leia: 4 to add
terraform apply tfplan                             # 6. cria
terraform output                                   # 7. nomes criados
terraform destroy                                  # 8. apague ao terminar
```

O passo 3 é o equivalente ao `aws sts get-caller-identity` da aula: **sempre confira em qual conta você está antes de um `apply`**. A variável do passo 4 vale só para aquele terminal.

## Versão AWS, com a nuvem de verdade

> **Região:** o curso usa `sa-east-1`, mas contas novas do plano gratuito da AWS (2026) só podem criar recursos numa região, e outra região falha com `AccessDenied ... service control policy`. Este exercício usa `us-east-2` por padrão; troque com `-var "regiao=..."` se a sua conta for de outra. O guia [Solução de problemas da parte 1.4](../../Solucao_de_Problemas/parte_1.4_aws_cli_e_regiao.md) explica esse erro e os dois anteriores (AWS CLI não instalada e PATH antigo no VS Code).

Instale a AWS CLI v2 (`winget install --exact --id Amazon.AWSCLI` ou o [instalador oficial](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)) e **feche e reabra o VS Code** para ele enxergar o novo PATH. Depois:

```powershell
aws configure sso                       # 1. login com credenciais temporárias (recomendado)
#   ou, como na aula: aws configure     #    (chave fixa, só numa conta de estudo)
aws sts get-caller-identity             # 2. confere QUAL conta e usuário estão ativos
cd aws
terraform init
terraform plan -out=tfplan              # 3. leia: 3 to add
terraform apply tfplan
terraform show                          # 4. lê o state de forma legível
terraform destroy                       # 5. apague ao terminar
```

## Custos

Os dois exercícios criam recursos **vazios**. Um bucket S3 vazio e uma Storage Account vazia custam praticamente zero, e grupos de recursos são gratuitos. O custo aparece quando se guarda dados ou se esquece o recurso ligado por meses. Por isso todo exercício termina com `destroy`.

## O que verifiquei

Rodei `init`, `validate`, `test` e TFLint nas duas pastas com Terraform 1.17.3, AWS provider 6.75.0 e azurerm 5.16.0: 3 de 3 testes em cada uma. Não rodei o `apply` de verdade, porque ele precisa da sua conta.
