# Banco de dados

O projeto usa SQLite. O arquivo `imovelconta.db` fica na pasta do projeto, fora do `/var/www`, então o Nginx não tem como entregar esse arquivo para ninguém.

## Migração

Quando clonei o projeto no servidor, a aplicação criou um banco novo, vazio. Eu só descobri isso porque o login não funcionava (contei em [problemas.md](problemas.md)). Os usuários que eu tinha cadastrado estavam no banco do meu notebook.

Para levar o banco sem arriscar perder nada:

No servidor, parei a API e fiz uma cópia do banco atual:

```bash
sudo systemctl stop imovelconta
cd ~/imovelconta
cp -p imovelconta.db imovelconta.db.backup
```

No notebook, com a aplicação local parada, enviei o banco com outro nome, para não substituir nada ainda:

```powershell
scp .\imovelconta.db usuario@ip-do-servidor:/home/usuario/imovelconta/imovelconta.db.novo
```

No servidor, conferi se o arquivo chegou inteiro e com os usuários:

```bash
python3 -c "import sqlite3; c=sqlite3.connect('imovelconta.db.novo'); print(c.execute('PRAGMA integrity_check').fetchone())"
python3 -c "import sqlite3; c=sqlite3.connect('imovelconta.db.novo'); print(c.execute('SELECT COUNT(*) FROM usuarios').fetchone()[0])"
```

Só depois de ver `ok` e o número certo de usuários eu troquei:

```bash
mv imovelconta.db.novo imovelconta.db
sudo systemctl start imovelconta
```

## Backup

Como agora o sistema tem dados reais, deixei o backup automático e em dois lugares.

**No servidor**, o script [backup-banco.sh](../scripts/backup-banco.sh) roda todo dia às 3h pelo `cron`:

```bash
crontab -e
```

```
0 3 * * * /home/usuario/imovelconta-infra/scripts/backup-banco.sh >> /home/usuario/backups/backup.log 2>&1
```

Usei a função de backup do próprio SQLite em vez de `cp`, porque assim a cópia sai inteira mesmo com a API rodando. O script também confere a integridade, compacta e apaga os backups com mais de 14 dias.

Depois que o sistema passou a guardar os PDFs das contas (na pasta `arquivos/` do projeto), o mesmo script também compacta essa pasta num `imovelconta-arquivos-....tar.gz`. Antes disso, o backup cobria só o banco, e os PDFs não tinham cópia nenhuma.

**No meu notebook**, o script [copiar-backups.ps1](../scripts/copiar-backups.ps1) busca esses backups pelo `scp` todo dia ao meio-dia, pelo Agendador de Tarefas do Windows. Se o notebook estiver desligado nesse horário, ele roda quando eu ligar. Assim, se o servidor tiver algum problema, os dados não se perdem.

Para o notebook entrar no servidor sem pedir senha, criei uma chave SSH:

```powershell
ssh-keygen -t ed25519
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh usuario@ip-do-servidor "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

E o agendamento no Windows:

```powershell
$acao = New-ScheduledTaskAction -Execute "powershell.exe" -Argument '-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "C:\caminho\copiar-backups.ps1"'
$quando = New-ScheduledTaskTrigger -Daily -At 12:00
$opcoes = New-ScheduledTaskSettingsSet -StartWhenAvailable
Register-ScheduledTask -TaskName "Backup ImovelConta" -Action $acao -Trigger $quando -Settings $opcoes
```

Os backups nunca vão para o GitHub, porque têm dados pessoais.
