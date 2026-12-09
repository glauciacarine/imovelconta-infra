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

Depois disso consegui abrir o sistema pelo navegador do notebook usando o IP do servidor.
