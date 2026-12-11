#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export MSYS_NO_PATHCONV=1
{
 printf '\\pset pager off\nBEGIN READ ONLY;\n'
 printf "DO \$\$ BEGIN IF current_database() <> 'practica912_lab' OR (SELECT count(*) FROM pago_semanal) <> 960 THEN RAISE EXCEPTION 'Reconstruya primero la base de laboratorio'; END IF; END \$\$;\n"
 for f in practica9-12/consultas/parte3/q[0-9][0-9].sql; do cat "$f"; done
 printf 'COMMIT;\n\\echo === 27 CONSULTAS COMPLETAS ===\n'
} | docker exec -i pg-curso psql -U postgres -d practica912_lab -X -v ON_ERROR_STOP=1 -P pager=off
