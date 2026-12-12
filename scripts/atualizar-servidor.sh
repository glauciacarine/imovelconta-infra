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

echo "==> Reiniciando o serviço (pode pedir a senha do sudo)"
sudo systemctl restart imovelconta
sleep 3

if ! systemctl is-active --quiet imovelconta; then
    echo "ERRO: o serviço não subiu. Últimas linhas do log:" >&2
    sudo journalctl -u imovelconta -n 30 --no-pager >&2
    exit 1
fi

# A API está no ar se responde 401 (precisa de login) nesta rota
codigo="$(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8000/api/auth/eu)"
if [ "$codigo" != "401" ] && [ "$codigo" != "200" ]; then
    echo "ERRO: a API respondeu $codigo em vez de 401." >&2
    exit 1
fi

echo "==> Servidor atualizado: $(git log --oneline -1)"
