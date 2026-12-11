#!/usr/bin/env bash
# Ejecutar exclusivamente contra contenedores locales de laboratorio.
set -euo pipefail
cd "$(dirname "$0")/.."
export MSYS_NO_PATHCONV=1
db=practica912_lab
container="${CONTENEDOR:-pg-curso}"
case "$container" in
  pg-curso|pg-practicas912-ci) ;;
  *) echo "Contenedor no autorizado: $container" >&2; exit 1 ;;
esac
run() { docker exec -i "$container" psql -X -v ON_ERROR_STOP=1 -P pager=off -U postgres -d "$db" "$@"; }
echo "=== RECONSTRUCCION LOCAL: $container / $db ==="
docker exec "$container" psql -X -v ON_ERROR_STOP=1 -U postgres -d postgres -c 'DROP DATABASE IF EXISTS practica912_lab;'
docker exec "$container" psql -X -v ON_ERROR_STOP=1 -U postgres -d postgres -c 'CREATE DATABASE practica912_lab;'
run < practica3/sql/esquema.sql
for f in practica4/migraciones/[0-9][0-9][0-9]-*.sql; do
  echo "=== $f ==="; run < "$f"
done
# Reutilizar la politica previa, sustituyendo exclusivamente el destino del GRANT DATABASE.
sed 's/ON DATABASE practica45/ON DATABASE practica912_lab/g' practica4/permisos/00-crear-roles.sql | run
CONTENEDOR="$container" PGUSER=postgres PGDATABASE="$db" bash practica4/poblar/poblar.sh
# Los cambios de este bloque se aplican a la base de pruebas.
for f in practica9-12/migraciones/[0-9][0-9][0-9]-*.sql; do
  echo "=== $f ==="; run < "$f"
done
echo "=== CONTEOS FINALES ==="
run < practica9-12/consultas/02-conteos.sql
echo "=== RECONSTRUCCION COMPLETA ==="
