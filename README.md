# imovelconta-infra

Aqui eu documento o servidor que montei para hospedar o [ImovelConta](https://github.com/glauciacarine/imovelconta), sistema que estou desenvolvendo com Angular e FastAPI para gerenciar imóveis, moradores e contas de consumo.

Eu queria entender o que acontece depois que o código fica pronto, então resolvi fazer o deploy num servidor Linux próprio em vez de usar uma plataforma pronta. Instalei e configurei tudo do zero, e anotei aqui o passo a passo e os problemas que tive no caminho.

**Situação atual:** a aplicação já funciona na minha rede local. Ainda estou configurando o domínio, o acesso externo e o HTTPS.

## Como ficou

```mermaid
flowchart LR
    U[Navegador] --> N[Nginx :80]
    N -->|/| A[Angular compilado]
    N -->|/api/| F[FastAPI 127.0.0.1:8000]
    F --> D[(SQLite)]
```

- O Nginx recebe todas as requisições. Ele entrega os arquivos do Angular e repassa o que começa com `/api/` para o FastAPI.
- O FastAPI só escuta em `127.0.0.1`, então não dá para acessar a API direto de fora do servidor, só pelo Nginx.
- A API roda como serviço do systemd: sobe sozinha quando o servidor liga e reinicia se cair.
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

## Organização

- `docs/` tem o passo a passo do que fiz, na ordem:
  - [servidor.md](docs/servidor.md): instalação e configuração inicial
  - [api.md](docs/api.md): FastAPI rodando como serviço
  - [nginx-angular.md](docs/nginx-angular.md): Nginx e publicação do front-end
  - [banco.md](docs/banco.md): migração do banco SQLite
  - [problemas.md](docs/problemas.md): os erros que apareceram e como resolvi
  - [proximos-passos.md](docs/proximos-passos.md)
- `config/` tem os arquivos de configuração do Nginx e do systemd que estou usando
- `scripts/` tem os scripts de publicar o front-end, fazer o backup do banco no servidor e copiar os backups para o notebook

Troquei usuário, IPs e caminhos pessoais por exemplos genéricos. Senhas, `.env` e banco de dados não ficam neste repositório.
