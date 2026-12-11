#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export MSYS_NO_PATHCONV=1
export CONTENEDOR=pg-practicas912-ci
docker compose up -d --wait
bash practica9-12/reconstruir.sh
run() { docker exec -i "$CONTENEDOR" psql -X -v ON_ERROR_STOP=1 -P pager=off -U postgres -d practica912_lab; }
echo "=== VISTAS ==="
run < practica9-12/consultas/03-pruebas-vistas.sql
echo "=== 27 CONSULTAS DEL PROYECTO ==="
{
  printf 'BEGIN READ ONLY;\n'
  for f in practica9-12/consultas/parte3/q[0-9][0-9].sql; do
    cat "$f"
    printf '\n'
  done
  printf 'COMMIT;\n'
} | run
echo "=== DISPARADORES ==="
run < practica9-12/consultas/05-pruebas-triggers.sql
echo "=== PROCEDIMIENTOS Y PERMISOS ==="
run < practica9-12/consultas/06-pruebas-procedimientos.sql
echo "=== CONTROL FINAL ==="
run <<'SQL'
DO $$ BEGIN
 IF (SELECT count(*) FROM contrato) <> 240 OR (SELECT count(*) FROM pago_semanal) <> 960 OR EXISTS (
  SELECT 1 FROM contrato c WHERE c.pagos_registrados <> (SELECT count(*) FROM pago_semanal p WHERE p.id_contrato=c.id_contrato)
 ) THEN RAISE EXCEPTION 'Fallo en control final'; END IF;
END $$;
SELECT count(*) AS contratos FROM contrato;
SELECT count(*) AS pagos FROM pago_semanal;
SQL
echo "=== INTEGRACION SEMANAL AUTOS COMPLETA ==="
