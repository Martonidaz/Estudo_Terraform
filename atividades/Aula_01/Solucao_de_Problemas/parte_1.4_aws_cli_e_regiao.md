# Aula 01 · Parte 1.4: problemas ao criar o primeiro bucket S3 e como resolver

> **Para quem é este guia:** para quem segue a parte 4 da Aula 01 do curso "Terraform: gerenciar infraestrutura como código e modularizar recursos" (Alura) **no Windows** e com uma **conta AWS criada a partir de 2026**.
> Todos os números de conta, IDs e e-mails abaixo são exemplos (`111122223333`, `<seu-email>`). Nunca publique as suas chaves de acesso.

Na prática da parte 4 aparecem três erros que o vídeo não mostra, porque o professor usa macOS e uma conta AWS no modelo antigo. Este guia explica cada erro na ordem em que ele aparece: **o sintoma, a causa, como diagnosticar e como corrigir.**

| # | Sintoma | Causa em uma frase | Correção |
|---|---|---|---|
| 1 | `aws : O termo 'aws' não é reconhecido...` | A AWS CLI não está instalada no Windows | Instalar a AWS CLI v2 |
| 2 | `aws --version` funciona fora do VS Code, mas não dentro dele | O VS Code guardou o PATH antigo | Fechar e reabrir o VS Code |
| 3 | `terraform apply` falha com `AccessDenied ... explicit deny in a service control policy` | Contas novas do plano gratuito só podem usar **uma região** | Usar a região do seu projeto (ex.: `us-east-2`) |

---

## Erro 1: o PowerShell não reconhece o comando `aws`

### Sintoma

```text
PS C:\...\terraform-alura> aws configure
aws : O termo 'aws' não é reconhecido como nome de cmdlet, função, arquivo de script ou programa operável.
    + CategoryInfo          : ObjectNotFound: (aws:String) [], CommandNotFoundException
```

### Causa

O PowerShell procura o programa `aws` nas pastas listadas na variável de ambiente `PATH` e não encontra nenhum. Ou seja, **a AWS CLI não está instalada**. O vídeo não mostra a instalação porque o professor já a tinha no macOS.

### Correção

Instale a AWS CLI **versão 2** com uma das opções abaixo:

```powershell
# Opção A: winget (gerenciador de pacotes do Windows)
winget install --exact --id Amazon.AWSCLI

# Opção B: instalador oficial MSI da AWS
msiexec.exe /i https://awscli.amazonaws.com/AWSCLIV2.msi
```

- `--exact --id Amazon.AWSCLI` instala exatamente o pacote oficial da Amazon, e não outro com nome parecido.
- `msiexec /i` roda o instalador MSI baixado do site oficial.
- **No Linux, não use `apt install awscli`:** esse pacote instala a versão 1, que é antiga. Use o instalador oficial da v2 (veja as fontes).

Depois, **abra um PowerShell novo** e confira:

```powershell
aws --version
# esperado: aws-cli/2.x.x Python/3.x.x Windows/...
```

---

## Erro 2: a CLI funciona num PowerShell comum, mas não no terminal do VS Code

### Sintoma

`aws --version` funciona num PowerShell aberto pelo menu Iniciar, mas o terminal integrado do VS Code continua dando o erro 1.

### Causa

O instalador acrescenta `C:\Program Files\Amazon\AWSCLIV2\` ao `PATH` do sistema. Só que **cada programa recebe uma cópia das variáveis de ambiente no momento em que é aberto**. O VS Code foi aberto antes da instalação, então todo terminal novo dentro dele herda a cópia antiga, sem a pasta da AWS CLI.

### Correção definitiva

Feche **todas** as janelas do VS Code e abra de novo. Se você abre o VS Code com `code .`, rode esse comando a partir de um PowerShell novo, porque o VS Code herda o ambiente do terminal que o abriu.

### Correção rápida, sem fechar o VS Code

Recarregue o `PATH` só na janela atual do terminal:

```powershell
$env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User")
aws --version
```

| Trecho | O que faz |
|---|---|
| `[Environment]::GetEnvironmentVariable("Path", "Machine")` | Lê o PATH do sistema, onde o instalador gravou a pasta da CLI |
| `[Environment]::GetEnvironmentVariable("Path", "User")` | Lê o PATH do seu usuário |
| `+ ";" +` | Junta os dois. No Windows, o `;` separa as pastas do PATH |
| `$env:Path = ...` | Troca o PATH **só desta janela**. Nada muda no sistema, e a troca some ao fechar a janela |

> **Regra para guardar:** instalou uma ferramenta de linha de comando (AWS CLI, Azure CLI, Terraform, TFLint), reabra o VS Code.

---

## Erro 3: `terraform apply` é negado por uma *service control policy*

### Sintoma

O `terraform plan` funciona e mostra `Plan: 1 to add`, mas o `terraform apply` falha:

```text
Error: creating S3 Bucket (primeiro-bucket-curso-alura-1): operation error S3: CreateBucket,
https response error StatusCode: 403, ... api error AccessDenied:
User: arn:aws:iam::111122223333:user/curso-alura is not authorized to perform: s3:CreateBucket
on resource: "arn:aws:s3:::primeiro-bucket-curso-alura-1"
with an explicit deny in a service control policy: arn:aws:organizations::444455556666:policy/o-xxxx/service_control_policy/p-xxxx
```

Isso acontece **mesmo com o usuário IAM tendo `AdministratorAccess`**, como o vídeo ensina.

### Por que o `plan` passa e o `apply` falha?

O `plan` só **lê**: compara o código com o state e consulta a API. O `apply` é o primeiro comando que **cria** algo na AWS, e por isso é nele que a permissão de criação é testada.

### Como a AWS decide se uma ação é permitida

Uma SCP (*Service Control Policy*) é uma regra da **AWS Organizations** que vale para todas as contas da organização e fica **acima** das permissões IAM. A avaliação segue esta ordem:

1. Há algum **deny explícito** (numa SCP, numa política IAM ou num permission boundary)? Se sim, a ação é **negada**, e nada mais importa.
2. Se não, a SCP permite a ação?
3. A política IAM do usuário permite a ação?

A ação só passa se as três etapas permitirem. Por isso o `AdministratorAccess` não resolve: ele atua na etapa 3, e a negação aconteceu na etapa 1.

### Diagnóstico passo a passo

**Passo 1: confirmar em qual conta a CLI está.**

```powershell
aws sts get-caller-identity
```

Compare o campo `Account` com o número da conta que aparece no canto superior direito do console da AWS.

**Passo 2: descobrir se a conta pertence a uma organização.**

```powershell
aws organizations describe-organization
```

- `AWSOrganizationsNotInUseException`: a conta é independente, e a causa é outra (veja permission boundaries e políticas IAM).
- Um JSON com `MasterAccountId` e `MasterAccountEmail`: a conta **é membro de uma organização**. Se o `MasterAccountEmail` é o seu próprio e-mail, a organização foi criada para você pelo cadastro novo da AWS (veja abaixo).

**Passo 3: ver como você está logado no console.** No CloudShell (ícone `>_` no topo do console), rode `aws sts get-caller-identity`. Se o `Arn` for `assumed-role/AccountFullAccessRole/...` e o nome no canto superior direito for algo como **"New Project"**, você está num **projeto do plano gratuito**.

### Causa: o cadastro novo da AWS (plano gratuito, 2026)

Contas AWS criadas pelo cadastro novo do **plano gratuito** não são mais contas independentes. A AWS cria:

- uma **AWS Organization** com uma conta de gestão que **fica escondida** de você, mesmo tendo o seu e-mail;
- uma conta-membro chamada **"Project"**, na qual você entra pelo papel `AccountFullAccessRole`;
- **SCPs aplicadas pela AWS**, que você não consegue ver nem editar enquanto estiver no plano gratuito. Uma delas **restringe o projeto a uma única região**. Outras bloqueiam alguns serviços de segurança pagos e aplicam um limite de gasto.

O vídeo foi gravado com uma conta no modelo antigo, sem organização e sem SCP. Lá qualquer região funciona, inclusive `sa-east-1` (São Paulo). Na conta nova, os pedidos para São Paulo são recusados porque a região do projeto é outra.

### Três "regiões" que não são a mesma coisa

| Onde | O que define | Muda o que a conta permite? |
|---|---|---|
| Região do **projeto** (definida no cadastro, pela SCP) | Onde a conta **pode** criar recursos | **Sim, é ela que manda** |
| `aws configure` → *Default region name* | Para onde a **CLI** envia pedidos quando você não informa a região | Não |
| `provider "aws" { region = "..." }` no Terraform | Para onde o **Terraform** envia as chamadas | Não |

O console abre na região do projeto. Por isso ele mostrava `us-east-2`, enquanto o código pedia `sa-east-1`.

### Correção adotada: usar a região do projeto

1. Descubra a região do projeto. É a que o console e o CloudShell abrem por padrão (no nosso caso, `us-east-2`, Ohio).
2. Use essa região no `main.tf`:

   ```hcl
   provider "aws" {
     region = "us-east-2" # região permitida no projeto do plano gratuito
   }

   resource "aws_s3_bucket" "primeiro_bucket" {
     bucket = "primeiro-bucket-curso-alura-1" # nome global: minúsculas, números e hífens
   }
   ```

3. Ajuste a região padrão da CLI:

   ```powershell
   aws configure set region us-east-2
   ```

4. Rode `terraform plan` e `terraform apply` de novo. O bucket é criado, com a mensagem `Apply complete! Resources: 1 added, 0 changed, 0 destroyed.`
5. Confira o que o Terraform registrou no state:

   ```powershell
   terraform show
   ```

   O `terraform show` **só lê** o arquivo `terraform.tfstate` e mostra cada recurso que o Terraform gerencia, com os atributos reais devolvidos pela AWS. Ele não cria, não muda e não apaga nada. Na saída, confira:
   - `# aws_s3_bucket.primeiro_bucket:`: o **endereço** do recurso, no formato `tipo.nome_interno`;
   - `bucket = "primeiro-bucket-curso-alura-1"`: o nome real, global;
   - `region = "us-east-2"`: a prova de que o bucket foi criado na região do projeto;
   - `arn`, `id` e `bucket_domain_name`: valores que só existem **depois** do apply. No `plan` eles apareciam como `(known after apply)`.

   Para ver só a lista de endereços, sem os atributos, use `terraform state list`.
6. Ao terminar de conferir, rode `terraform destroy` para não deixar recurso ligado. Depois disso, `terraform show` responde `The state file is empty. No resources are represented.`

**O apply que falhou não deixou nada para trás:** ele parou antes de criar o bucket, então o state continua vazio. Para conferir, rode `terraform state list`, que deve voltar sem nenhuma linha.

### E se eu quiser mesmo usar `sa-east-1`?

- **Ativar o plano pago** dá acesso à conta de gestão, onde as políticas podem ser alteradas. Isso remove as proteções de gasto do plano gratuito, então não recomendamos fazer só para o curso.
- Para aprender Terraform, a região não muda nada no código, só o valor de uma linha. As regiões `us-east-*` costumam ser mais baratas que São Paulo.

### Alternativa que também apareceu na investigação: namespace regional do S3

Desde março de 2026, o S3 permite criar buckets num **namespace exclusivo da conta**, com nome no formato `<nome>-<id-da-conta>-<região>-an`. Uma organização pode exigir esse formato por SCP, usando a condição `s3:x-amz-bucket-namespace`. **Essa não foi a causa no nosso caso**, mas, se a mensagem de erro de uma SCP citar essa condição, a solução é usar esse formato de nome.

---

## Equivalente na Azure (padrão da empresa)

| Passo | AWS (curso) | Azure |
|---|---|---|
| Instalar a CLI | `winget install --exact --id Amazon.AWSCLI` | `winget install --exact --id Microsoft.AzureCLI` |
| Conferir a instalação | `aws --version` | `az version` |
| Entrar | `aws configure` (cola as chaves) | `az login` (abre o navegador, sem chave para guardar) |
| Quem sou eu | `aws sts get-caller-identity` | `az account show` |
| Escolher onde criar | região no provider | `az account set --subscription "<id>"` e `location` no recurso |
| Regras acima das permissões | SCP (AWS Organizations) | Azure Policy (assinatura ou grupo de gerenciamento) |

O erro 2 (PATH no VS Code) acontece igual depois de instalar a Azure CLI. Na Azure, um bloqueio parecido com o erro 3 aparece como `RequestDisallowedByPolicy`, e costuma ser uma Azure Policy que restringe as regiões permitidas (`allowedLocations`).

---

## Boas práticas que este caso reforça

- **Nunca compartilhe chaves de acesso** (`AWS Access Key ID` e `Secret Access Key`), nem em chat, nem em print, nem no Git. Se uma vazar, desative a chave no IAM e crie outra.
- **Leia a mensagem de erro inteira.** O trecho `explicit deny in a service control policy` já dizia onde estava o problema.
- **Confirme a identidade antes de criar recursos:** `aws sts get-caller-identity` (AWS) ou `az account show` (Azure).
- **Use o mínimo de permissão necessário.** O `AdministratorAccess` do vídeo serve só para estudo.
- **Destrua o que criou para estudar:** `terraform destroy`.

## Fontes

- AWS: [Instalar ou atualizar a AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
- AWS: [Lógica de avaliação de políticas (deny explícito, SCP, IAM)](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_evaluation-logic.html)
- AWS: [Service control policies (SCPs)](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_manage_policies_scps.html)
- AWS: [Namespaces de buckets S3 de uso geral](https://docs.aws.amazon.com/AmazonS3/latest/userguide/gpbucketnamespaces.html)
- Wiz (análise independente, set. 2026): [Exploring the new AWS Sign Up experience](https://www.wiz.io/blog/exploring-the-new-aws-sign-up-experience). A AWS não documenta publicamente cada regra das SCPs do plano gratuito, por isso a restrição de região foi confirmada na prática: o `apply` passou ao trocar para a região do projeto.
- Microsoft: [Instalar a Azure CLI no Windows](https://learn.microsoft.com/cli/azure/install-azure-cli-windows)

*Registro: problema encontrado e resolvido em 14/12/2026, com AWS CLI v2, Terraform 1.17.3 e Windows/PowerShell.*
