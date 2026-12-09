# Problemas que tive

Quase nada funcionou de primeira. O que mais aprendi foi a parar de mudar configuração no chute e ler o log primeiro.

## A API não subia

A primeira vez que rodei o Uvicorn, ele fechava logo. Faltava a `SECRET_KEY`, porque o `.env` não vem junto com o `git clone` (e não deveria vir mesmo). Criei o `.env` no servidor e resolveu.

## "Executable path specifies a directory"

Ao ativar o serviço, apareceu `Failed to start imovelconta.service`. Com

```bash
sudo journalctl -u imovelconta -n 20 --no-pager
```

vi esse erro: o `ExecStart` estava apontando para uma pasta, não para o Python. Conferi o caminho com `readlink -f .venv/bin/python`, corrigi a linha, rodei `daemon-reload` e `restart`, e o serviço ficou `active`.

## Estava "active", mas o curl não conectava

Essa me confundiu. O `systemctl is-active` dizia `active`, mas o curl dava `Failed to connect to 127.0.0.1 port 8000`.

No journalctl apareceu:

```
Error: Got unexpected extra arguments (host 127.0.0.1 --port 8000)
```

Eu tinha digitado `host` sem os dois hífens. O Uvicorn caía na hora, o systemd reiniciava, caía de novo... Por isso às vezes aparecia como `active`. Corrigi para `--host` e funcionou.

Aprendi que `active` não quer dizer que está funcionando. Tem que testar.

## Nginx: invalid URL prefix

O `nginx -t` falhou com `invalid URL prefix in /etc/nginx/sites-enabled/imovelconta:6`. Era erro de digitação no `proxy_pass` da linha 6. Corrigi para `http://127.0.0.1:8000;`.

## Erro 500

Quando abri pelo navegador, deu `500 Internal Server Error`. O `index.html` estava lá, então fui ver o log:

```bash
sudo tail -n 15 /var/log/nginx/error.log
```

Apareceu `rewrite or internal redirection cycle while internally redirecting to "/index.html"`. O Nginx não conseguia usar o `index.html` e ficava redirecionando para ele mesmo. Dei permissão de leitura na pasta e conferi o `root` na configuração:

```bash
sudo chmod -R a+rX /var/www/imovelconta
```

Depois disso a página abriu.

## O login não aceitava minha senha

A página abria, mas o login dava "usuário ou senha inválidos", com a mesma senha que funcionava no notebook.

Antes de mexer no código, fui verificando por partes:

1. A API estava no ar? Não estava: o serviço tinha parado. Reiniciei e o `/docs` voltou a dar 200, mas o login continuou falhando.
2. Qual banco a aplicação estava usando? `find . -name "*.db" -not -path "./.venv/*"`
3. Quantos usuários tinha nele? **Zero.**

O banco do servidor tinha sido criado vazio no clone. Fiz a migração descrita em [banco.md](banco.md), e o login funcionou.

## Comandos que mais usei

```bash
systemctl status imovelconta
sudo journalctl -u imovelconta -n 30 --no-pager
curl -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8000/docs
sudo nginx -t
sudo tail -n 20 /var/log/nginx/error.log
```
