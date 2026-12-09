# Compila o Angular e envia para o servidor.
# Uso: .\publicar-frontend.ps1 -Servidor usuario@ip-do-servidor -Frontend C:\caminho\imovelconta\frontend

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

    $arquivos = Get-ChildItem ".\dist\frontend\browser" | ForEach-Object { $_.FullName }
    scp -r @arquivos "${Servidor}:$Destino"
    if ($LASTEXITCODE -ne 0) { throw "Erro no scp" }

    Write-Host "Front-end enviado"
}
finally {
    Pop-Location
}
