# Copia os backups do ImovelConta do servidor para o notebook.
# Roda todo dia pelo Agendador de Tarefas do Windows.

$Servidor = "usuario@ip-do-servidor"
$Pasta = "C:\caminho\da\pasta\de\backups"
$Log = "$Pasta\copia.log"

scp -B -p -o ServerAliveInterval=15 "${Servidor}:/home/usuario/backups/*.gz" "$Pasta"
if ($LASTEXITCODE -eq 0) { $resultado = "OK" } else { $resultado = "ERRO $LASTEXITCODE" }
Add-Content $Log "$(Get-Date -Format 'yyyy-MM-dd HH:mm') $resultado"

# banco: mantém 90 dias
Get-ChildItem $Pasta -Filter "imovelconta-2*.db.gz" |
    Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-90) } |
    Remove-Item

# PDFs: cada arquivo já tem todos os PDFs, então 14 dias bastam
Get-ChildItem $Pasta -Filter "imovelconta-arquivos-*.tar.gz" |
    Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-14) } |
    Remove-Item
