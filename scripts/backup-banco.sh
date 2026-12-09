#!/usr/bin/env bash
# Backup do SQLite do ImovelConta.
# Usei a função de backup do próprio sqlite3 (pelo Python) em vez de cp,
# para a cópia sair inteira mesmo com a API rodando.
#
# Uso: ./backup-banco.sh [banco] [pasta_destino]

set -euo pipefail

BANCO="${1:-$HOME/imovelconta/imovelconta.db}"
DESTINO="${2:-$HOME/backups}"
DIAS=14

[ -f "$BANCO" ] || { echo "Banco não encontrado: $BANCO" >&2; exit 1; }

mkdir -p "$DESTINO"
chmod 700 "$DESTINO"

ARQ="$DESTINO/imovelconta-$(date +%Y%m%d-%H%M%S).db"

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

# apaga backups com mais de 14 dias
find "$DESTINO" -name 'imovelconta-*.db.gz' -mtime +"$DIAS" -delete

echo "Backup feito: $ARQ.gz"
