# Publicação na internet

O servidor fica na minha casa, conectado no Wi-Fi de um modem da operadora. Eu não tenho a senha desse modem, então não dava para abrir porta nem fixar IP. A saída foi usar o **Cloudflare Tunnel**: um programa no servidor (`cloudflared`) abre uma conexão de dentro para fora até a Cloudflare, e as visitas chegam por ela.

```mermaid
flowchart LR
    V[Visitante] -->|HTTPS| CF[Cloudflare]
    CF -->|túnel| T[cloudflared no servidor]
    T -->|http://localhost:80| N[Nginx]
```

## 1. Domínio na Cloudflare

O domínio é `.com.br`, comprado no Registro.br. A Cloudflare não vende `.com.br`, mas dá para conectar um domínio que já é seu.

1. Criei a conta na Cloudflare (plano Free) e ativei a verificação em duas etapas.
2. Adicionei o domínio. A Cloudflare importou os registros DNS que já existiam.
3. Na tela de robôs de IA, bloqueei os de treinamento. Como o sistema só mostra a tela de login para quem não entrou, isso faz pouca diferença, mas não vi motivo para liberar.
4. No Registro.br, em **Alterar servidores DNS**, troquei os servidores do Registro.br pelos dois da Cloudflare, deixando os campos de DNSSEC em branco.

A troca levou um tempo para valer. Enquanto isso, fui adiantando o túnel.

## 2. Túnel

No painel da Cloudflare, em **Networking → Tunnels**, criei o túnel `imovelconta`, escolhi Debian 64-bit e rodei no servidor os comandos que ela mostra:

- o primeiro instala o `cloudflared`;
- o segundo (`sudo cloudflared service install <token>`) cria um serviço no systemd, que liga o túnel sozinho quando o servidor liga.

```bash
systemctl is-active cloudflared
systemctl is-enabled cloudflared
```

O token é uma senha: quem tiver ele consegue rodar o túnel. Ele não fica neste repositório.

## 3. Rota

No túnel, adicionei uma rota do tipo **Published application**:

| Campo | Valor |
|---|---|
| Domínio | o domínio do sistema, sem subdomínio |
| Serviço | `http://localhost:80` |

O túnel entrega a visita ao Nginx dentro do próprio servidor, em HTTP comum. Quem cuida do HTTPS para o visitante é a Cloudflare.

## 4. Modo produção

No `.env` do servidor, troquei `AMBIENTE=desenvolvimento` por `AMBIENTE=producao` e reiniciei a API. No código, isso faz o cookie de login só trafegar por HTTPS.

Efeito colateral: pelo IP da rede local (`http://...`) a página abre, mas o login não funciona. Agora eu uso sempre o domínio, até em casa.

## 5. Teste

Abri o domínio numa janela anônima e depois pelo celular, fora do Wi-Fi. A página abriu com o cadeado, e o login funcionou.

## Limite de login com a Cloudflare

Com o túnel, todas as visitas chegam ao Nginx vindas do próprio servidor. Por isso o limite de tentativas de login usa o cabeçalho `CF-Connecting-IP`, que a Cloudflare preenche com o IP real de cada visitante (veja [nginx-angular.md](nginx-angular.md)).
