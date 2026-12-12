# Publica uma versão nova do ImovelConta com um comando só, do notebook.
#
# Uso (na pasta scripts do imovelconta-infra):
#   .\publicar.ps1 -Mensagem "O que mudou nesta versão"
#
# O que ele faz, em ordem (e para no primeiro erro):
#   1. confere se nenhum arquivo proibido vai para o GitHub (.env, banco, PDFs, backups...)
#   2. faz o commit e o push do projeto
#   3. entra no servidor: backup, git pull, bibliotecas, restart e teste da API
#   4. compila e envia as telas (Angular)
#   5. limpa o cache da Cloudflare (se o token estiver no config.ps1)
#   6. confere se o site abre
#
# Opções: -SemTelas (pula o passo 4), -SemServidor (pula o passo 3).

param(
    [Parameter(Mandatory = $true)] [string] $Mensagem,
    [switch] $SemTelas,
    [switch] $SemServidor
)

$ErrorActionPreference = "Stop"

$config = Join-Path $PSScriptRoot "config.ps1"
if (-not (Test-Path $config)) {
    throw "Falta o arquivo config.ps1. Copie o config.exemplo.ps1 para config.ps1 e preencha."
}
. $config

function Passo($texto) { Write-Host ""; Write-Host "==> $texto" -ForegroundColor Cyan }

# ---------- 1. Nada proibido no commit ----------
Passo "Conferindo os arquivos que vão para o GitHub"
Push-Location $PastaApp
try {
    $mudancas = git status --porcelain
    # (o nome pode vir entre aspas quando tem acento, por isso o "? no fim)
    $proibidos = $mudancas | Where-Object {
        $_ -match '(^|[\\/ "])\.env"?$' -or $_ -match '\.(db|pdf|xlsx?|gz)"?$' -or
        $_ -match '(^|[\\/ "])arquivos[\\/]' -or $_ -match 'historico-.*\.json"?$'
    }
    if ($proibidos) {
        Write-Host $proibidos
        throw "Estes arquivos não podem ir para o GitHub. Tire-os da pasta (ou ponha no .gitignore) e rode de novo."
    }

    # ---------- 2. Commit e push ----------
    if ($mudancas) {
        Passo "Enviando para o GitHub"
        git add -A
        git commit -m $Mensagem
        if ($LASTEXITCODE -ne 0) { throw "Erro no git commit" }
    }
    else {
        Passo "Nada novo para enviar ao GitHub"
    }
    git push
    if ($LASTEXITCODE -ne 0) { throw "Erro no git push" }
}
finally {
    Pop-Location
}

# ---------- 3. Servidor ----------
if (-not $SemServidor) {
    Passo "Atualizando o servidor (pode pedir a senha do sudo do Acer)"
    ssh -t -o ServerAliveInterval=15 $Servidor "cd ~/imovelconta-infra && git pull -q --ff-only && bash scripts/atualizar-servidor.sh"
    if ($LASTEXITCODE -ne 0) { throw "Erro ao atualizar o servidor. Veja as mensagens acima." }
}

# ---------- 4. Telas ----------
if (-not $SemTelas) {
    Passo "Compilando e enviando as telas"
    & (Join-Path $PSScriptRoot "publicar-frontend.ps1") -Servidor $Servidor -Frontend (Join-Path $PastaApp "frontend")
}

# ---------- 5. Cache da Cloudflare ----------
if ($CloudflareToken -and $CloudflareZona) {
    Passo "Limpando o cache da Cloudflare"
    $resposta = Invoke-RestMethod -Method Post `
        -Uri "https://api.cloudflare.com/client/v4/zones/$CloudflareZona/purge_cache" `
        -Headers @{ Authorization = "Bearer $CloudflareToken" } `
        -ContentType "application/json" -Body '{"purge_everything":true}'
    if (-not $resposta.success) { throw "A Cloudflare recusou a limpeza do cache." }
    Start-Sleep -Seconds 5
}
else {
    Write-Host ""
    Write-Host "Falta limpar o cache: Cloudflare > Caching > Configuration > Purge Everything." -ForegroundColor Yellow
}

# ---------- 6. Site no ar ----------
Passo "Conferindo o site"
$pagina = Invoke-WebRequest -Uri $Site -UseBasicParsing -TimeoutSec 30
if ($pagina.StatusCode -ne 200) { throw "O site respondeu $($pagina.StatusCode)." }

Write-Host ""
Write-Host "Pronto! Versão publicada. Abra o site e aperte Ctrl+Shift+R." -ForegroundColor Green
