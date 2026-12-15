# Git recusa o push: "exceeds GitHub's file size limit of 100.00 MB"

Guia para o time. Os caminhos e nomes abaixo são exemplos.

## O sintoma

```text
remote: error: File <projeto>/.terraform/providers/registry.terraform.io/hashicorp/aws/<versao>/windows_amd64/terraform-provider-aws_v<versao>_x5.exe is 791.94 MB; this exceeds GitHub's file size limit of 100.00 MB
remote: error: GH001: Large files detected.
remote: pre-receive hook declined
```

## A causa

O comando `terraform init` baixa o provider (o plugin da AWS, da Azure etc.) para a pasta `.terraform/` do projeto. O executável do provider AWS passa de 700 MB. Se essa pasta entrar num commit, o GitHub recusa o push, porque o limite por arquivo é 100 MB.

A pasta `.terraform/` **nunca** deve ir para o Git: ela é recriada por qualquer pessoa com `terraform init`.

## O que vai e o que não vai para o Git

| Item | Vai para o Git? | Motivo |
|---|---|---|
| `*.tf` | Sim | É o código |
| `.terraform.lock.hcl` | **Sim** | Fixa as versões e os hashes dos providers |
| `.terraform/` | **Não** | Providers baixados, centenas de MB |
| `terraform.tfstate` e `*.tfstate.*` | **Não** | O state pode ter segredos em texto puro |
| `*.tfvars` | Depende | Sim se não tiver segredo; senão, ignore e versione um `.example` |

## A correção (PowerShell), quando os commits ainda não foram enviados

Como o push foi recusado, nada disso chegou ao GitHub. Dá para refazer o commit local sem a pasta pesada. Os arquivos continuam no disco.

1. Entre na raiz do repositório e veja o que será enviado:

   ```powershell
   git status
   git log origin/main..HEAD --oneline
   ```

2. Desfaça os commits locais **mantendo as alterações** (se houver mais de um commit, eles viram um só):

   ```powershell
   git reset --soft origin/main
   ```

3. Crie o `.gitignore` na raiz do repositório (`-Encoding ascii` evita um caractere invisível no início do arquivo):

   ```powershell
   @'
   .terraform/
   *.tfstate
   *.tfstate.*
   crash.log
   '@ | Add-Content -Encoding ascii .gitignore
   ```

4. Tire a pasta pesada da área de preparação (ela continua no disco) e inclua o `.gitignore`:

   ```powershell
   git restore --staged <caminho-do-projeto>/.terraform
   git add .gitignore
   ```

5. Confira que nada de `.terraform/` ou de state está na lista. O comando abaixo **não deve** mostrar nada:

   ```powershell
   git diff --cached --name-only | Select-String "\.terraform/|\.tfstate"
   ```

6. Faça o commit e o push:

   ```powershell
   git commit -m "Adiciona exercícios de Terraform"
   git push origin main
   ```

## Se o erro continuar depois de criar o .gitignore

O `.gitignore` só impede arquivos **novos** de entrar. Se a pasta `.terraform/` já foi commitada antes, o arquivo grande continua dentro de um commit antigo, e o push envia todos os commits que ainda não estão no GitHub. Por isso a mesma mensagem volta, às vezes com o caminho de uma versão antiga da pasta (por exemplo, antes de uma reorganização de pastas).

A correção é a mesma do passo a passo acima, desfazendo **todos** os commits locais (não só o último) com `git reset --soft origin/main`, e conferindo no fim se algum objeto grande ainda será enviado:

```powershell
git fetch origin
git reset --soft origin/main
git diff --cached --name-only | Select-String "\.terraform/|\.tfstate"
```

O último comando não deve mostrar nada. Se mostrar, tire a pasta da área de preparação (`git rm -r --cached --quiet "<caminho>/.terraform"`) e repita a conferência. Depois do `git commit`, confira se algum objeto acima de 50 MB ainda vai ser enviado (não deve listar nada):

```powershell
git rev-list --objects origin/main..HEAD | git cat-file --batch-check="%(objectname) %(objectsize) %(rest)" | Where-Object { [long]($_ -split ' ')[1] -gt 50MB }
```

Só então rode `git push origin main`.

## O aviso "LF will be replaced by CRLF"

É só informativo. Em Windows, o Git converte o fim de linha dos arquivos de texto ao gravar na pasta. Não impede o commit nem o push, e o Terraform lê os dois formatos. Não precisa fazer nada.

## Se o arquivo grande já estiver em commits enviados

Aí o histórico do repositório remoto também contém a pasta, e o `reset` acima não basta. Isso exige reescrever o histórico (por exemplo, com `git filter-repo`), o que muda commits já publicados. Alinhe com o time antes.

## Como evitar

- Crie o `.gitignore` **antes** do primeiro `git add` num projeto Terraform. O modelo oficial está em `github.com/github/gitignore` (arquivo `Terraform.gitignore`).
- Antes de cada commit, rode `git status` e leia a lista.
- Para não baixar o mesmo provider de 700 MB em cada projeto, use um cache compartilhado de providers (`plugin_cache_dir` no arquivo de configuração do Terraform).
- Evite manter repositórios Git dentro de pastas sincronizadas pelo OneDrive: a sincronização pode corromper a pasta `.git` e envia a pasta `.terraform/` para a nuvem à toa.

## Fontes

- GitHub, limites de tamanho de arquivo: https://docs.github.com/repositories/working-with-files/managing-large-files/about-large-files-on-github
- HashiCorp, lock de dependências (.terraform.lock.hcl): https://developer.hashicorp.com/terraform/language/files/dependency-lock
- HashiCorp, cache de plugins: https://developer.hashicorp.com/terraform/cli/config/config-files#provider-plugin-cache
- Modelo de .gitignore para Terraform: https://github.com/github/gitignore/blob/main/Terraform.gitignore
