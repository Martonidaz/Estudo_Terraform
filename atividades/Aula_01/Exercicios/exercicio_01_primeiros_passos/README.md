# Exercício 01: primeiros passos (Aula 01, parte 1)

**Objetivo:** viver o ciclo completo do Terraform sem nenhuma nuvem. O código gera um nome aleatório (`random_pet`) e grava um arquivo JSON (`local_file`) que *depende* desse nome.

| Arquivo | Papel |
|---|---|
| `versions.tf` | Versões exigidas do Terraform e dos providers |
| `variables.tf` | Entradas, com tipo, descrição e validação |
| `main.tf` | Recursos (o estado desejado) |
| `outputs.tf` | Saídas |
| `terraform.tfvars.example` | Modelo de valores |
| `tests/basico.tftest.hcl` | Testes automatizados |

## Roteiro (PowerShell, dentro desta pasta)

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars  # 1. cria seus valores
terraform init      # 2. baixa os providers e cria o .terraform.lock.hcl
terraform fmt       # 3. formata o código
terraform validate  # 4. confere sintaxe e referências
terraform test      # 5. roda os testes (devem passar 2 de 2)
terraform plan      # 6. MOSTRA o que vai ser feito, sem fazer nada
terraform apply     # 7. executa (pede confirmação: digite yes)
terraform plan      # 8. de novo: deve dizer "No changes" (idempotência)
terraform state list    # 9. lista o que o Terraform está gerenciando
terraform graph         # 10. imprime o grafo de dependências (formato DOT)
terraform destroy   # 11. apaga tudo o que foi criado
```

## O que observar

- **Passo 6:** os sinais `+` (criar), `~` (alterar) e `-` (destruir). O plano é um *diff* entre o código e o state.
- **Passo 8:** rodar o mesmo código duas vezes não muda nada. Isso se chama **idempotência**: aplicar `f` de novo sobre o resultado não altera o resultado, ou seja, `f(f(x)) = f(x)`.
- **Passo 10:** `local_file.configuracao` aponta para `random_pet.sufixo`. O Terraform monta um **grafo dirigido acíclico (DAG)** e cria os recursos numa ordem topológica: primeiro quem não depende de ninguém.
- **Experimento:** troque `ambiente = "dev"` por `"hml"` no `terraform.tfvars` e rode `plan`. Repare que o `random_pet` é **substituído** (por causa do `keepers`) e o arquivo também. Depois tente `"producao"` e veja a validação recusar.
