#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export MSYS_NO_PATHCONV=1
{
  printf '\\pset pager off\n'
  printf '%s\n' "DO \$\$ BEGIN IF current_database() <> 'practica912_lab' THEN RAISE EXCEPTION 'Solo base de laboratorio'; END IF; END \$\$;"
  cat practica9-12/migraciones/005-tabla-rendimiento.sql
  cat practica9-12/consultas/rendimiento/01-sin-indice.sql
  cat practica9-12/migraciones/006-indice-rendimiento.sql
  cat practica9-12/consultas/rendimiento/02-con-indice.sql
} | docker exec -i -e PGCLIENTENCODING=UTF8 pg-curso psql -U postgres -d practica912_lab -X -v ON_ERROR_STOP=1 -P pager=off
