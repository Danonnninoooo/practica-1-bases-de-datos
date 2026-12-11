#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export MSYS_NO_PATHCONV=1
c=pg-practicas912-ci
admin() { docker exec "$c" psql -X -v ON_ERROR_STOP=1 -U postgres -d postgres -c "$1"; }
run() { docker exec -i "$c" psql -X -v ON_ERROR_STOP=1 -P pager=off -U postgres -d "$1"; }
docker compose up -d --wait
admin 'DROP DATABASE IF EXISTS universidad_disparadores;'
admin 'DROP DATABASE IF EXISTS universidad_avanzada;'
admin 'CREATE DATABASE universidad_avanzada;'
run universidad_avanzada < practica9-12/universidad/01-DDL-reconstruido.sql
run universidad_avanzada < practica9-12/universidad/02-DML-reconstruido.sql
run universidad_avanzada < practica9-12/cuestionario-21-40.sql
admin 'CREATE DATABASE universidad_disparadores TEMPLATE universidad_avanzada;'
run universidad_disparadores < practica9-12/universidad/04-disparadores.sql
run universidad_disparadores < practica9-12/universidad/05-pruebas.sql
echo '=== INTEGRACION UNIVERSIDAD COMPLETA ==='
