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

Fiz o script [backup-banco.sh](../scripts/backup-banco.sh). Ainda falta agendar no cron.
