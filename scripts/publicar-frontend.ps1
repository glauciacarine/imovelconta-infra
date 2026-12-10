# Compila o Angular e envia para o servidor.
# Uso: .\publicar-frontend.ps1 -Servidor usuario@ip-do-servidor -Frontend C:\caminho\imovelconta\frontend
#
# O index.html vai por último: assim ele só passa a apontar para os arquivos
# novos depois que todos eles já chegaram inteiros ao servidor.

param(
    [Parameter(Mandatory = $true)] [string] $Servidor,
    [string] $Frontend = ".\frontend",
    [string] $Destino = "/var/www/imovelconta/"
)

$ErrorActionPreference = "Stop"
Push-Location $Frontend
try {
    npx ng build --configuration production
    if ($LASTEXITCODE -ne 0) { throw "Erro no build" }

    $saida = ".\dist\frontend\browser"
    $arquivos = Get-ChildItem $saida -Exclude "index.html" | ForEach-Object { $_.FullName }

    scp -o ServerAliveInterval=15 -r @arquivos "${Servidor}:$Destino"
    if ($LASTEXITCODE -ne 0) { throw "Erro no scp dos arquivos" }

    scp -o ServerAliveInterval=15 "$saida\index.html" "${Servidor}:$Destino"
    if ($LASTEXITCODE -ne 0) { throw "Erro no scp do index.html" }

    Write-Host "Front-end enviado. Se usar Cloudflare, faça o Purge Everything."
}
finally {
    Pop-Location
}
