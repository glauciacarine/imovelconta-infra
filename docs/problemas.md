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

## A API não subia depois de reiniciar o servidor

Desliguei o servidor à noite e, quando liguei no dia seguinte, o Nginx estava `active`, mas a API estava `inactive`.

```bash
systemctl is-enabled imovelconta
```

Deu `disabled`. Lá no começo, quando o serviço estava com erro, eu tinha desativado ele com `disable --now` para não ficar tentando subir. Depois que corrigi o erro, passei a ligar a API com `start` e `restart`, mas nunca refiz o `enable`. Então ela funcionava enquanto o servidor estava ligado, mas não voltava sozinha depois de reiniciar.

```bash
sudo systemctl enable --now imovelconta
```

Aprendi a diferença: `start` liga agora, `enable` faz ligar sozinho no boot. E que reiniciar o servidor é um bom teste para ver se tudo realmente sobe sozinho.

## O SSH parou de conectar

Fui enviar a chave SSH para o servidor e deu `Connection timed out`. O IP do servidor tinha mudado: o modem dá um IP novo de vez em quando. Descobri o novo com `hostname -I` direto no servidor.

Tentei duas coisas para não depender do IP:

- **Fixar o IP no modem:** não deu, porque o modem é da operadora e eles não passam a senha.
- **Chamar o servidor pelo nome (`servidor-acer.local`) com o Avahi:** instalei o `avahi-daemon` e liberei a porta 5353/udp no UFW só para a rede local. Também mudei o perfil da rede no Windows para Privado. Mesmo assim, o notebook não encontrava o nome. Provavelmente o modem bloqueia esse tipo de anúncio no Wi-Fi.

Deixei com o IP mesmo. Se mudar, o log da cópia de backups mostra `ERRO`, e eu atualizo o IP no script. O túnel da Cloudflare não depende do IP, então o site não é afetado.

## "Senha incorreta" no sudo sem eu ter digitado nada

O comando de instalação do `cloudflared` tem várias linhas. Colei tudo de uma vez, a primeira linha pediu a senha do `sudo`, e o terminal usou as linhas seguintes como se fossem a senha.

A solução foi rodar `sudo -v` antes, digitar a senha, e só depois colar o bloco de comandos.

## O túnel ficava em "activating"

Depois de instalar o serviço do túnel, a conexão SSH caiu no meio do comando. O serviço ficou em `activating` sem nunca ficar `active`. No log:

```bash
sudo journalctl -u cloudflared -n 30 --no-pager
```

apareceu:

```
Failed to read token file: open /etc/cloudflared/token: no such file or directory
```

O `service install` tinha criado o serviço, mas a queda interrompeu antes de salvar o token. Ficou uma instalação pela metade, reiniciando sem parar.

```bash
sudo cloudflared service uninstall
```

e instalei de novo. Dessa vez entrei com `ssh -o ServerAliveInterval=15 ...`, que manda um sinal a cada 15 segundos para a conexão não cair, e esperei o comando terminar antes de digitar qualquer coisa.

Aproveitei para trocar o token do túnel (**Rotate token** no painel), porque o antigo tinha aparecido inteiro num print do terminal.

## Página em branco depois de publicar uma versão nova

Publiquei as telas novas e o site abriu em branco. No console do navegador (F12) apareceu:

```
Uncaught SyntaxError: Unexpected end of input   main-....js
```

Ou seja, o arquivo principal do Angular chegou cortado. O que aconteceu:

1. Abri o site enquanto o `scp` ainda estava enviando os arquivos.
2. A Cloudflare buscou o `main-....js` pela metade e guardou essa cópia em cache.
3. Quando o envio terminou, o arquivo no servidor estava certo (conferi o tamanho com `ls -l`), mas a Cloudflare continuava entregando a cópia cortada.

O que resolveu: **Caching → Configuration → Purge Everything** na Cloudflare, e **Ctrl + Shift + R** no navegador, que também tinha guardado a versão antiga.

Para não acontecer de novo:
- o script de publicação agora envia o `index.html` **por último**, então ele só aponta para os arquivos novos quando todos já chegaram;
- o Nginx manda o navegador sempre conferir o `index.html` (`Cache-Control: no-cache`);
- depois de publicar, faço o Purge Everything por garantia.

## O administrador criado "sumiu"

Criei um administrador testando no notebook e ele não aparecia no site. Não sumiu: o notebook e o servidor têm bancos separados. O de teste fica no notebook, e o de verdade, no servidor. O que é real eu faço pelo site.

## Comandos que mais usei

```bash
systemctl status imovelconta
systemctl is-enabled imovelconta
sudo journalctl -u imovelconta -n 30 --no-pager
curl -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8000/docs
sudo nginx -t
sudo tail -n 20 /var/log/nginx/error.log
systemctl is-active cloudflared
sudo journalctl -u cloudflared -n 30 --no-pager
```
