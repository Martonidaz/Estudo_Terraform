# Atividades de Terraform

Pasta de prática que acompanha o curso da Alura *Terraform: gerenciar infraestrutura como código e modularizar recursos*. Cada exercício segue as boas práticas oficiais da HashiCorp, e todo arquivo vem comentado linha a linha.

## Estrutura

```
atividades/
├── README.md                  ← este arquivo
├── .gitignore                 ← o que NUNCA vai para o Git (state, segredos, .venv)
├── .editorconfig              ← estilo de código igual em qualquer editor
├── .tflint.hcl                ← regras do linter TFLint
├── pre-commit-config.exemplo.yaml ← renomeie para .pre-commit-config.yaml (ver passo 4)
├── requirements-dev.txt       ← ferramentas Python instaladas no venv
├── scripts/
│   └── verificar-ambiente.ps1 ← confere a instalação e roda os testes de todas as aulas
├── modulos/                   ← módulos reutilizáveis (criados ao longo do curso)
├── Apendice_Fundamentos/
│   └── slide_fundamentos.pptx ← fundamentos de IaC e Terraform, com fontes
├── Aula_01/                   ← 17 partes
│   ├── slide_aula_1.1.pptx … ← mapas mentais, um por parte (1.1 a 1.4 prontos)
│   ├── slide_atividades_aula_1.pptx ← atividades de múltipla escolha da Alura, na ordem das tarefas
│   ├── Solucao_de_Problemas/  ← erros reais encontrados e como resolver
│   └── Exercicios/
│       ├── exercicio_01_primeiros_passos/       ← parte 1: ciclo completo sem nuvem
│       ├── exercicio_02_primeiro_projeto/       ← parte 2: os 4 comandos, plano salvo
│       ├── exercicio_03_linguagem_hcl/          ← parte 3: blocos, tipos e expressões
│       └── exercicio_04_primeiro_recurso_nuvem/ ← parte 4: S3 (aws/) e Storage (azure/)
├── Aula_02/                   ← 17 partes
│   ├── slide_aula_2.1.pptx …
│   └── Exercicios/
│       ├── exercicio_01_variaveis/              ← partes 1 e 2: bloco variable e precedência
│       ├── exercicio_03_outputs_data_source/    ← parte 3: dois projetos, um publica e outro lê
│       └── exercicio_04_expressoes_funcoes/     ← parte 4: funções, count, for_each e for
├── Aula_03/ … Aula_06/        ← mesma estrutura, preenchida conforme o curso avança
```

Cada exercício é uma pasta com o código e um `README.md`, que é o enunciado: o que fazer, o que observar e onde o curso difere das boas práticas. Uma pasta (e não um `.md` solto) porque o código Terraform precisa morar junto da explicação. No GitHub, o `README.md` aparece automaticamente ao abrir a pasta.

### Por que funcionar com qualquer provedor?

O Terraform **não** esconde as diferenças entre Azure, AWS e GCP: um recurso `azurerm_storage_account` só existe na Azure. O que torna o código portável é a **organização**:

1. **Mesma interface, implementações diferentes.** Um módulo `modulos/armazenamento` recebe sempre as mesmas variáveis (`projeto`, `ambiente`, `tags`) e devolve as mesmas saídas, e por dentro usa o provider da nuvem escolhida.
2. **Convenções que não dependem da nuvem.** Nomes `<projeto>-<ambiente>`, tags obrigatórias e validação de entradas valem em qualquer provedor.
3. **Começar sem nuvem.** O exercício 01 da Aula 01 usa os providers `local` e `random`, então você aprende o ciclo `init → plan → apply → destroy` sem conta, sem custo e sem risco.

## Instalação (Windows), uma vez só

Abra o PowerShell **dentro da pasta `atividades`**.

### 1. Terraform (obrigatório)

```powershell
winget install --id Hashicorp.Terraform -e
```

Feche e reabra o terminal (para o PATH ser recarregado) e confira com `terraform version`. A versão precisa ser **1.17 ou mais nova, e menor que 2.0**. Se o `winget` não estiver disponível, baixe o `.zip` em <https://developer.hashicorp.com/terraform/install>, extraia o `terraform.exe` numa pasta e adicione essa pasta ao PATH.

### 2. TFLint (recomendado)

```powershell
choco install tflint
```

Ou baixe o `tflint_windows_amd64.zip` em <https://github.com/terraform-linters/tflint/releases> e coloque o `.exe` no PATH.

### 3. venv com as ferramentas Python (sempre usamos venv)

```powershell
python -m venv .venv                                    # cria o ambiente isolado
.\.venv\Scripts\Activate.ps1                            # ativa (o prompt mostra "(.venv)")
python -m pip install --upgrade pip                     # atualiza o instalador
python -m pip install -r requirements-dev.txt           # instala o pre-commit
```

> O **Terraform não é um pacote Python**, então ele fica instalado no sistema. O venv guarda as ferramentas Python que usamos *em volta* dele, como o `pre-commit`, sem misturar com outros projetos.

### 4. Ativar o pre-commit (só depois que a pasta estiver num repositório Git)

```powershell
Rename-Item pre-commit-config.exemplo.yaml .pre-commit-config.yaml  # ativa a configuração
pre-commit install          # passa a rodar fmt, validate e tflint a cada commit
pre-commit run --all-files  # roda tudo agora, uma vez
```

## Verificação: minha máquina está pronta?

```powershell
.\scripts\verificar-ambiente.ps1
```

Se o Windows bloquear o script: `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass` (vale só para aquele terminal).

Os itens 1 a 5 rodam uma vez; os itens 6 a 10 rodam **para cada projeto dentro das pastas `Aula_XX`** (toda pasta que tem um `versions.tf`), então cada exercício novo entra na verificação sozinho. O que cada verificação prova:

| # | Verificação | O que prova | Se falhar |
|---|---|---|---|
| 1 | `terraform` no PATH, versão 1.17 a 1.x | A CLI está instalada e é compatível com `required_version` | Seção Instalação, passo 1 |
| 2 | `tflint` no PATH | O linter está disponível | Passo 2 (opcional) |
| 3 | `git` no PATH | Dá para versionar e usar o pre-commit | Instalar o Git |
| 4 | `.venv` existe | O ambiente Python isolado foi criado | Passo 3 |
| 5 | `pre-commit` dentro do venv | As ferramentas Python estão no lugar certo | Passo 3 |
| 6 | `terraform init` | Consegue baixar providers do Registry (rede e proxy OK) | Ver proxy/firewall da rede |
| 7 | `terraform fmt -check` | O código segue a formatação oficial | `terraform fmt -recursive` |
| 8 | `terraform validate` | Sintaxe e referências estão corretas | Ler a mensagem de erro |
| 9 | `terraform test` | Os testes do exercício passam | Ler qual `run` falhou |
| 10 | `tflint` | Nenhuma má prática detectada | Ler a regra apontada |

O resultado esperado é **Reprovados: 0** (com os exercícios atuais, são 50 aprovados). Antes de entregar, rodei este mesmo script num Linux com Terraform 1.17.3 e TFLint 0.66.0: os itens 1, 3 e 6 a 10 passaram (o venv não existia lá, por isso 4 e 5 falharam, como esperado).

> **Rede da corretora:** se o item 6 falhar só no computador do trabalho, o provável é o proxy corporativo bloqueando `registry.terraform.io`. Isso é comum e se resolve com o time de infraestrutura, não no código.

## Versões fixadas (dezembro de 2026)

| Item | Versão | Onde está |
|---|---|---|
| Terraform | `~> 1.17` (testado com 1.17.3) | `versions.tf` de cada exercício |
| provider `hashicorp/local` | `~> 2.9` | idem |
| provider `hashicorp/random` | `~> 3.9` | idem |
| TFLint | testado com 0.66.0 | instalado no sistema |
| pre-commit | 4.7.0 | `requirements-dev.txt` |
| pre-commit-terraform | v1.110.0 | `.pre-commit-config.yaml` |

## Boa prática para times com Windows, Linux e Mac

O `.terraform.lock.hcl` guarda os *hashes* dos providers **da sua plataforma**. Para que o mesmo lock funcione em todas as máquinas (e no CI, que normalmente é Linux), gere-o para várias plataformas:

```powershell
terraform providers lock -platform=windows_amd64 -platform=linux_amd64 -platform=darwin_arm64
```
