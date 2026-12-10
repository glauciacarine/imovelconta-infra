#!/usr/bin/env bash
# Backup do ImovelConta: o banco SQLite e os PDFs das contas.
# Para o banco, usei a função de backup do próprio sqlite3 (pelo Python)
# em vez de cp, para a cópia sair inteira mesmo com a API rodando.
#
# Uso: ./backup-banco.sh [pasta_do_projeto] [pasta_destino]

set -euo pipefail

PROJETO="${1:-$HOME/imovelconta}"
DESTINO="${2:-$HOME/backups}"
BANCO="$PROJETO/imovelconta.db"
DIAS=14
DATA="$(date +%Y%m%d-%H%M%S)"

[ -f "$BANCO" ] || { echo "Banco não encontrado: $BANCO" >&2; exit 1; }

mkdir -p "$DESTINO"
chmod 700 "$DESTINO"

# ---------- Banco ----------
ARQ="$DESTINO/imovelconta-$DATA.db"

python3 - "$BANCO" "$ARQ" <<'PY'
import sqlite3, sys
origem = sqlite3.connect(f"file:{sys.argv[1]}?mode=ro", uri=True)
copia = sqlite3.connect(sys.argv[2])
origem.backup(copia)
resultado = copia.execute("PRAGMA integrity_check").fetchone()[0]
copia.close()
origem.close()
if resultado != "ok":
    sys.exit("Backup com problema: " + resultado)
PY

gzip "$ARQ"
chmod 600 "$ARQ.gz"
echo "Backup do banco: $ARQ.gz"

# ---------- PDFs das contas ----------
if [ -d "$PROJETO/arquivos" ]; then
    PDFS="$DESTINO/imovelconta-arquivos-$DATA.tar.gz"
    tar -czf "$PDFS" -C "$PROJETO" arquivos
    chmod 600 "$PDFS"
    echo "Backup dos PDFs: $PDFS"
fi

# apaga backups com mais de 14 dias
find "$DESTINO" \( -name 'imovelconta-*.db.gz' -o -name 'imovelconta-arquivos-*.tar.gz' \) -mtime +"$DIAS" -delete
