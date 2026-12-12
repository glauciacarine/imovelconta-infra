# Configuração do publicar.ps1. Este arquivo NÃO vai para o GitHub (está no .gitignore).
# Para criar: copie o config.exemplo.ps1 para config.ps1 e preencha.

# Usuário e endereço do servidor (Acer)
$Servidor = "usuario@192.168.0.10"

# Pasta do projeto ImovelConta no notebook
$PastaApp = "C:\caminho\para\imovelconta"

# Site, para conferir no fim se está no ar
$Site = "https://www.imovelconta.com.br"

# Cloudflare (opcional): com os dois preenchidos, o script limpa o cache sozinho.
# Token: Cloudflare > My Profile > API Tokens > Create Token > Custom token,
#        permissão "Zone > Cache Purge > Purge", só para o domínio do site.
# Zona:  página inicial do domínio na Cloudflare, coluna da direita, "Zone ID".
$CloudflareToken = ""
$CloudflareZona = ""
