<#
=====================================================================
verificar-ambiente.ps1
Confere, passo a passo, se a sua máquina está pronta para as atividades
de Terraform, e roda os testes de TODOS os exercícios (Aula_XX\Exercicios\...).

Como executar (PowerShell, a partir da pasta "atividades"):
    .\scripts\verificar-ambiente.ps1

Se o Windows bloquear scripts, libere só para esta sessão do terminal:
    Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
=====================================================================
#>

# Para o script no primeiro erro inesperado, em vez de seguir em silêncio.
$ErrorActionPreference = "Stop"

# $PSScriptRoot = pasta deste script (scripts\). A raiz é a pasta de cima.
$Raiz = Split-Path -Parent $PSScriptRoot

# Contadores para o resumo final.
$script:Aprovados = 0
$script:Reprovados = 0

# Função auxiliar: imprime [OK] ou [FALHA] e conta o resultado.
function Registrar([string]$Nome, [bool]$Passou, [string]$Detalhe) {
    if ($Passou) {
        Write-Host "[OK]    $Nome  $Detalhe" -ForegroundColor Green
        $script:Aprovados++
    } else {
        Write-Host "[FALHA] $Nome  $Detalhe" -ForegroundColor Red
        $script:Reprovados++
    }
}

# Função auxiliar: o comando existe no PATH?
function Existe([string]$Comando) {
    return [bool](Get-Command $Comando -ErrorAction SilentlyContinue)
}

Write-Host "`n=== 1. Ferramentas instaladas ===" -ForegroundColor Cyan

# 1.1 Terraform: precisa existir E ser da série 1.x a partir da 1.17
# (a mesma regra do required_version em versions.tf).
if (Existe "terraform") {
    # `terraform version -json` devolve JSON; ConvertFrom-Json vira objeto.
    $v = (terraform version -json | ConvertFrom-Json).terraform_version
    $ok = ([version]$v -ge [version]"1.17.0") -and ([version]$v -lt [version]"2.0.0")
    Registrar "terraform" $ok "versão $v (esperado >= 1.17 e < 2.0)"
} else {
    Registrar "terraform" $false "não encontrado no PATH. Veja o README, seção Instalação."
}

# 1.2 TFLint (linter). Recomendado, não obrigatório para o exercício rodar.
if (Existe "tflint") {
    $v = (tflint --version | Select-Object -First 1)
    Registrar "tflint" $true $v
} else {
    Registrar "tflint" $false "não encontrado. Veja o README, seção Instalação."
}

# 1.3 Git: necessário para o pre-commit e para versionar.
if (Existe "git") {
    Registrar "git" $true (git --version)
} else {
    Registrar "git" $false "não encontrado."
}

Write-Host "`n=== 2. Ambiente virtual Python (venv) ===" -ForegroundColor Cyan

# 2.1 O venv existe? Ele fica em .venv\ dentro da pasta atividades.
$VenvPython = Join-Path $Raiz ".venv\Scripts\python.exe"
if (Test-Path $VenvPython) {
    Registrar "venv" $true "encontrado em .venv"

    # 2.2 O pre-commit está instalado DENTRO do venv?
    $PreCommit = Join-Path $Raiz ".venv\Scripts\pre-commit.exe"
    if (Test-Path $PreCommit) {
        Registrar "pre-commit (venv)" $true (& $PreCommit --version)
    } else {
        Registrar "pre-commit (venv)" $false "rode: .\.venv\Scripts\python -m pip install -r requirements-dev.txt"
    }
} else {
    Registrar "venv" $false "rode: python -m venv .venv"
}

Write-Host "`n=== 3. Testes de todos os exercícios ===" -ForegroundColor Cyan

if (Existe "terraform") {
    # Procura, dentro de cada pasta Aula_XX, as pastas que têm um
    # versions.tf: cada uma é um projeto Terraform (ex.: exercicio_04_...\aws
    # e exercicio_04_...\azure). Ignora .terraform, onde ficam os providers.
    # Assim, cada exercício novo entra na verificação automaticamente.
    $Exercicios = Get-ChildItem -Path $Raiz -Directory -Filter "Aula_*" |
        Get-ChildItem -Recurse -Filter "versions.tf" |
        Where-Object { $_.FullName -notmatch "[\\/]\.terraform[\\/]" } |
        ForEach-Object { $_.Directory } |
        Sort-Object FullName

    foreach ($Pasta in $Exercicios) {
        # Mostra o caminho relativo, ex.: Aula_01\Exercicios\exercicio_04_...\aws
        $Nome = $Pasta.FullName.Substring($Raiz.Length + 1)
        Write-Host "`n--- $Nome ---" -ForegroundColor Cyan
        # Push-Location entra na pasta e Pop-Location volta, mesmo se der erro.
        Push-Location $Pasta.FullName
        try {
            # $LASTEXITCODE é o código de saída do último programa: 0 = sucesso.

            # init: baixa os providers e cria o .terraform.lock.hcl.
            terraform init -input=false -no-color | Out-Null
            Registrar "init" ($LASTEXITCODE -eq 0) ""

            # fmt: o código está no formato oficial? (-check não altera nada)
            terraform fmt -check -recursive | Out-Null
            Registrar "fmt" ($LASTEXITCODE -eq 0) "(se falhar: terraform fmt -recursive)"

            # validate: sintaxe e referências estão corretas?
            terraform validate -no-color | Out-Null
            Registrar "validate" ($LASTEXITCODE -eq 0) ""

            # test: roda os testes de tests\*.tftest.hcl.
            terraform test -no-color
            Registrar "test" ($LASTEXITCODE -eq 0) ""

            # tflint: só se estiver instalado.
            if (Existe "tflint") {
                tflint --init --config "$Raiz/.tflint.hcl" | Out-Null
                tflint --config "$Raiz/.tflint.hcl"
                Registrar "tflint" ($LASTEXITCODE -eq 0) ""
            }
        } finally {
            Pop-Location
        }
    }
} else {
    Write-Host "Pulando os testes: Terraform não está instalado." -ForegroundColor Yellow
}

Write-Host "`n=== Resumo ===" -ForegroundColor Cyan
Write-Host "Aprovados: $script:Aprovados   Reprovados: $script:Reprovados"

# Código de saída 1 se algo falhou: permite usar o script em CI no futuro.
if ($script:Reprovados -gt 0) { exit 1 } else { exit 0 }
