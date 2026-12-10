# Nginx e Angular

## Build

Compilo o Angular no meu notebook:

```bash
cd frontend
npx ng build --configuration production
```

Os arquivos ficam em `dist/frontend/browser`.

## Envio para o servidor

No servidor, criei a pasta que o Nginx vai servir:

```bash
sudo mkdir -p /var/www/imovelconta
sudo chown "$USER":"$USER" /var/www/imovelconta
```

E do notebook, pelo PowerShell:

```powershell
scp -r .\dist\frontend\browser\* usuario@ip-do-servidor:/var/www/imovelconta/
```

Depois fiz o script [publicar-frontend.ps1](../scripts/publicar-frontend.ps1), que faz o build e o envio de uma vez.

## Configuração do Nginx

O arquivo está em [config/nginx-imovelconta.conf](../config/nginx-imovelconta.conf). Ativei o site e desativei a página padrão do Nginx:

```bash
sudo nano /etc/nginx/sites-available/imovelconta
sudo ln -s /etc/nginx/sites-available/imovelconta /etc/nginx/sites-enabled/imovelconta
sudo rm /etc/nginx/sites-enabled/default
sudo nginx -t
sudo systemctl reload nginx
```

O `nginx -t` me salvou mais de uma vez. Ele testa a configuração antes de aplicar e mostra a linha com erro.

O `try_files ... /index.html` é necessário porque o Angular controla as rotas no navegador. Sem ele, se você recarregar a página em `/apartamentos`, por exemplo, o Nginx procura um arquivo com esse nome e devolve 404.

## Cache e tamanho de upload

Duas coisas que acrescentei depois:

- `client_max_body_size 10m`: o Nginx recusa uploads acima de 1 MB por padrão, e os PDFs das contas passam disso.
- `Cache-Control: no-cache` no `index.html`: o navegador sempre confere se a página principal mudou. Os `.js` e `.css` podem ficar em cache à vontade, porque o Angular muda o nome deles a cada versão.

## Limite de tentativas de login

Antes de colocar na internet, adicionei um limite no Nginx para ninguém ficar testando senhas: 5 tentativas seguidas por IP e, depois disso, uma a cada 12 segundos. Quem passa do limite recebe o código 429.

O limite vale só para `/api/auth/login` e `/api/auth/pedir-senha`, então o resto do sistema não é afetado.

Quando o acesso vier pela Cloudflare, todo mundo chega ao Nginx pelo mesmo caminho. Por isso uso o cabeçalho `CF-Connecting-IP`, que traz o IP real de cada visitante. Sem isso, um visitante errando a senha bloquearia todos.

Pensei em bloquear a conta depois de algumas senhas erradas, mas aí qualquer pessoa poderia bloquear a conta de alguém de propósito. O limite por IP não tem esse problema.

Depois disso consegui abrir o sistema pelo navegador do notebook usando o IP do servidor.
