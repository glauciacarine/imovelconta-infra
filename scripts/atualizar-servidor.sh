#!/usr/bin/env bash
# Atualiza o ImovelConta no servidor: backup, código novo, bibliotecas (se mudaram),
# reinício do serviço e teste da API. Para no primeiro erro.
#
# Normalmente é chamado pelo publicar.ps1, do notebook. Para rodar à mão, no Acer:
#   bash ~/imovelconta-infra/scripts/atualizar-servidor.sh

set -euo pipefail

PROJETO="${1:-$HOME/imovelconta}"
cd "$PROJETO"

echo "==> Backup do banco"
bash "$HOME/imovelconta-infra/scripts/backup-banco.sh" "$PROJETO"

echo "==> Baixando o código novo"
antes="$(sha1sum requirements.txt)"
git pull --ff-only

# shellcheck disable=SC1091
source .venv/bin/activate
if [ "$antes" != "$(sha1sum requirements.txt)" ]; then
    echo "==> requirements.txt mudou: instalando bibliotecas"
    pip install -q -r requirements.txt
else
    echo "==> Bibliotecas sem mudança"
fi

echo "==> Reiniciando o serviço"
sudo systemctl restart imovelconta

# O servidor é um notebook antigo: a API pode levar vários segundos para subir.
# Testa a cada segundo, por até 30 segundos. Ela está no ar quando responde 401
# (precisa de login) nesta rota.
echo "==> Esperando a API responder"
codigo="000"
for _ in $(seq 1 30); do
    codigo="$(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8000/api/auth/eu || true)"
    if [ "$codigo" = "401" ] || [ "$codigo" = "200" ]; then
        break
    fi
    sleep 1
done

if [ "$codigo" != "401" ] && [ "$codigo" != "200" ]; then
    echo "ERRO: a API não respondeu em 30 segundos (último código: $codigo)." >&2
    if ! systemctl is-active --quiet imovelconta; then
        echo "O serviço não está rodando. Últimas linhas do log:" >&2
        sudo journalctl -u imovelconta -n 30 --no-pager >&2
    fi
    exit 1
fi

echo "==> Servidor atualizado: $(git log --oneline -1)"
