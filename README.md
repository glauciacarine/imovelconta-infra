# imovelconta-infra

Aqui eu documento o servidor que montei para hospedar o [ImovelConta](https://github.com/glauciacarine/imovelconta), sistema que estou desenvolvendo com Angular e FastAPI para gerenciar imóveis, moradores e contas de consumo.

Eu queria entender o que acontece depois que o código fica pronto, então resolvi fazer o deploy num servidor Linux próprio em vez de usar uma plataforma pronta. Instalei e configurei tudo do zero, e anotei aqui o passo a passo e os problemas que tive no caminho.

**Situação atual:** o sistema está no ar com domínio próprio e HTTPS, e já está sendo usado de verdade. O acesso de fora chega ao servidor por um túnel da Cloudflare, sem nenhuma porta aberta no roteador.

## Como ficou

```mermaid
flowchart LR
    U[Navegador] -->|HTTPS| CF[Cloudflare]
    CF -->|túnel| T[cloudflared]
    T --> N[Nginx :80]
    N -->|/| A[Angular compilado]
    N -->|/api/| F[FastAPI 127.0.0.1:8000]
    F --> D[(SQLite)]
```

- O Nginx recebe todas as requisições. Ele entrega os arquivos do Angular e repassa o que começa com `/api/` para o FastAPI.
- O FastAPI só escuta em `127.0.0.1`, então não dá para acessar a API direto de fora do servidor, só pelo Nginx.
- A API roda como serviço do systemd: sobe sozinha quando o servidor liga e reinicia se cair.
- O acesso pela internet passa por um túnel da Cloudflare. O `cloudflared` roda no servidor e abre a conexão de dentro para fora, então não precisei abrir porta no roteador (que é da operadora e eu nem tenho a senha). O HTTPS também fica por conta da Cloudflare.
- Compilo o Angular no meu notebook e envio só os arquivos prontos, então não precisei instalar Node no servidor.

## O que usei

- Debian 13 sem interface gráfica
- SSH para acessar o servidor do meu notebook
- UFW como firewall
- Nginx
- Python 3.13, FastAPI e Uvicorn
- Angular
- SQLite
- systemd
- Cloudflare (DNS, túnel e HTTPS)

## Organização

- `docs/` tem o passo a passo do que fiz, na ordem:
  - [servidor.md](docs/servidor.md): instalação e configuração inicial
  - [api.md](docs/api.md): FastAPI rodando como serviço
  - [nginx-angular.md](docs/nginx-angular.md): Nginx e publicação do front-end
  - [banco.md](docs/banco.md): migração do banco SQLite e backups
  - [publicacao.md](docs/publicacao.md): domínio, túnel da Cloudflare e HTTPS
  - [publicar-com-um-comando.md](docs/publicar-com-um-comando.md): publicar uma versão nova com um comando só
  - [monitoramento.md](docs/monitoramento.md): aviso por e-mail se o site cair
  - [problemas.md](docs/problemas.md): os erros que apareceram e como resolvi
  - [proximos-passos.md](docs/proximos-passos.md)
- `config/` tem os arquivos de configuração do Nginx e do systemd que estou usando
- `scripts/` tem os scripts de publicar uma versão nova (tudo de uma vez ou só o front-end), atualizar o servidor, fazer o backup do banco e copiar os backups para o notebook

Troquei usuário, IPs e caminhos pessoais por exemplos genéricos. Senhas, `.env` e banco de dados não ficam neste repositório.
