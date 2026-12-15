# Exercício 02: instalação e primeiro projeto (Aula 01, parte 2)

Acompanha a aula *Instalação e Primeiro Projeto*. A instalação você já fez e conferiu com o `verificar-ambiente.ps1` (10 de 10). Aqui praticamos os **quatro comandos** da aula num projeto mínimo, sem nuvem, e acrescentamos o que o curso não mostra: o plano salvo e os códigos de saída.

## O que o curso faz e o que fazemos aqui

| Tema | No curso | Aqui, e por quê |
|---|---|---|
| Windows | Recomenda instalar o WSL (Ubuntu) | Opcional. O Terraform roda nativo no Windows, e você já validou. O WSL vale a pena quando o time e o CI usam Linux, para os comandos ficarem idênticos. |
| Instalação | `choco install terraform` ou repositório APT | Você usou o Chocolatey para o TFLint. Qualquer gerenciador serve; o importante é conferir a versão depois. |
| Versão | Gravado com a 1.14.7 | Você tem a 1.17.3, e o `required_version = "~> 1.17"` garante que o código só roda numa versão compatível. |
| Conferir instalação | `terraform --version` | `terraform version` (forma documentada; as duas funcionam). |
| Primeiro projeto | Um `main.tf` vazio | Arquivos separados por papel e versões fixadas desde o primeiro dia. |
| `plan` e `apply` | `plan` mostra, `apply` mostra de novo e pede confirmação | Em equipe, salve o plano com `-out` e aplique **exatamente** aquele plano (ver roteiro). |

### Duas correções sobre a aula

1. **O state é um arquivo, não uma pasta.** O `terraform.tfstate` é um arquivo JSON. A pasta `.terraform/` é outra coisa: guarda os providers baixados pelo `init`.
2. **O `destroy` executa de verdade.** A aula dá a entender que o `destroy` só mostra um resumo e que depois é preciso rodar `apply`. Na verdade, `terraform destroy` mostra o plano de destruição, pede `yes` e apaga tudo ali mesmo. Ele é um atalho para `terraform apply -destroy`. Quem só *mostra* a destruição é o `terraform plan -destroy`.

## Os quatro comandos e o que cada um mexe

| Comando | Lê | Escreve | Altera a infraestrutura? |
|---|---|---|---|
| `terraform init` | `.tf` (blocos `terraform` e `provider`) | `.terraform/` e `.terraform.lock.hcl` | Não |
| `terraform plan` | `.tf`, state e a infraestrutura real | Nada (ou o arquivo do plano, com `-out`) | Não |
| `terraform apply` | O mesmo que o `plan` (ou um plano salvo) | `terraform.tfstate` | **Sim** |
| `terraform destroy` | State e infraestrutura real | `terraform.tfstate` | **Sim**, apaga tudo |

## Roteiro (PowerShell, dentro desta pasta)

```powershell
terraform init                                # 1. baixa o provider "local"
terraform fmt -check                          # 2. formatação ok? (sem saída = ok)
terraform validate                            # 3. sintaxe e referências
terraform test                                # 4. 3 testes devem passar

terraform plan -out=tfplan                    # 5. calcula o plano e SALVA em tfplan
terraform show tfplan                         # 6. relê o plano salvo
terraform apply tfplan                        # 7. aplica EXATAMENTE o plano salvo (não pede yes)
Get-Content .\saida\ola.txt                   # 8. confere o arquivo criado
Get-Content .\terraform.tfstate               # 9. abre o state e procure "local_file"

terraform plan -detailed-exitcode             # 10. sem mudanças
$LASTEXITCODE                                 #     → 0
terraform plan -var "mensagem=Mudou" -detailed-exitcode
$LASTEXITCODE                                 # 11. com mudanças → 2

terraform plan -destroy                       # 12. só MOSTRA a destruição
terraform destroy                             # 13. destrói de verdade (pede yes)
```

## O que observar

- **Passo 7:** um plano salvo é aplicado sem perguntar nada, porque a revisão já aconteceu no passo 6. Isso garante que o que foi revisado é o que será executado, mesmo que alguém mude o código entre um comando e outro. É o padrão em pipelines de CI.
- **Passo 9:** o state guarda o ID, o caminho e até o hash do conteúdo. Por isso ele nunca vai para o Git: num recurso de nuvem, ali podem estar senhas.
- **Passos 10 e 11, códigos de saída do `-detailed-exitcode`:** `0` = nada a fazer, `1` = erro, `2` = há mudanças. Um pipeline usa isso para decidir se precisa pedir aprovação.
- **Passo 11:** o plano diz `must be replaced` e `1 to add, 0 to change, 1 to destroy`. O provider `local` não sabe editar um arquivo no lugar, então ele apaga e recria. É a operação `-/+` (substituir) da seção sobre o plano no documento de fundamentos.

Rodei os passos 1 a 13 num Linux com Terraform 1.17.3 antes de entregar: 3 de 3 testes passaram, o TFLint não apontou nada e os códigos de saída foram 2, 0 e o plano de substituição, como descrito.
