# Publicar uma versão com um comando

No começo eu publicava cada versão à mão: commit, push, entrar no servidor, backup, `git pull`,
`pip install`, `restart`, compilar o Angular, enviar os arquivos e limpar o cache da Cloudflare.
Eram uns 15 passos, e esquecer um deles deixava o site pela metade (a tela nova chamando uma
rota que o servidor ainda não tinha). Por isso juntei tudo em dois scripts.

## Os scripts

| Script | Onde roda | O que faz |
|---|---|---|
| [`scripts/publicar.ps1`](../scripts/publicar.ps1) | notebook (PowerShell) | confere os arquivos, commit e push, chama o servidor, publica as telas, limpa o cache e confere o site |
| [`scripts/atualizar-servidor.sh`](../scripts/atualizar-servidor.sh) | servidor | backup, `git pull`, bibliotecas (só se o `requirements.txt` mudou), `restart` e teste da API |
| `scripts/config.ps1` | notebook | endereço do servidor, pastas e token da Cloudflare. **Não vai para o GitHub** |

Os dois param no primeiro erro. Antes do commit, o `publicar.ps1` recusa seguir se encontrar
arquivos que não podem ir para o GitHub: `.env`, banco de dados, PDFs, planilhas, backups ou a
pasta `arquivos/`.

## Preparar (uma vez só)

No notebook, na pasta `scripts` do `imovelconta-infra`:

```powershell
Copy-Item config.exemplo.ps1 config.ps1
notepad config.ps1
```

Preencho o servidor, a pasta do projeto e, se quiser a limpeza automática do cache, o token e a
zona da Cloudflare. O token é criado em **My Profile → API Tokens → Create Token → Custom token**,
só com a permissão **Zone → Cache Purge → Purge** e só para o meu domínio. Assim, mesmo que vazasse,
ele só serviria para limpar o cache.

## Usar

```powershell
.\publicar.ps1 -Mensagem "O que mudou nesta versão"
```

O servidor pede a senha do `sudo` uma vez, para reiniciar o serviço. No fim aparece
**"Pronto! Versão publicada."**

Opções:
- `-SemTelas`: quando só o back-end mudou;
- `-SemServidor`: quando só as telas mudaram.
