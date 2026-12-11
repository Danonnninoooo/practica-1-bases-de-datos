#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export MSYS_NO_PATHCONV=1
c=pg-practicas912-ci
datos=practica9-12/sismos/datos
for t in dim_sismos dim_tiempo dim_zonas fact_impacto_sismos_imputed; do
  test -s "$datos/$t.csv" || { echo "Falta $datos/$t.csv" >&2; exit 1; }
done
docker compose up -d --wait
admin() { docker exec "$c" psql -X -v ON_ERROR_STOP=1 -U postgres -d postgres -c "$1"; }
run() { docker exec -i -e PGCLIENTENCODING=UTF8 "$c" psql -X -v ON_ERROR_STOP=1 -P pager=off -U postgres -d sismos_analiticas_lab; }
admin 'DROP DATABASE IF EXISTS sismos_analiticas_lab;'
admin 'CREATE DATABASE sismos_analiticas_lab;'
{
cat <<'SQL'
BEGIN;
CREATE TABLE dim_sismos(id_sismo integer PRIMARY KEY,magnitud double precision);
CREATE TABLE dim_tiempo(id_tiempo integer PRIMARY KEY,fecha date,anio integer,mes integer);
CREATE TABLE dim_zonas(id_zonas integer PRIMARY KEY,nom_ent varchar(100));
CREATE TABLE fact_impacto_sismos_imputed(id_sismo integer REFERENCES dim_sismos,id_tiempo integer REFERENCES dim_tiempo,id_zonas integer REFERENCES dim_zonas);
SQL
for t in dim_sismos dim_tiempo dim_zonas fact_impacto_sismos_imputed; do
  printf 'COPY %s FROM STDIN WITH (FORMAT csv, HEADER true);\n' "$t"
  cat "$datos/$t.csv"
  printf '\\.\n'
done
cat <<'SQL'
COMMIT;
DO $$
BEGIN
 IF (SELECT count(*) FROM dim_sismos) <> 3 OR (SELECT count(*) FROM dim_tiempo) <> 3
 OR (SELECT count(*) FROM dim_zonas) <> 2 OR (SELECT count(*) FROM fact_impacto_sismos_imputed) <> 2 THEN
   RAISE EXCEPTION 'Conteos del subconjunto inesperados';
 END IF;
 IF NOT EXISTS (
   SELECT 1 FROM dim_sismos s JOIN dim_tiempo t ON t.id_tiempo=s.id_sismo
   WHERE t.fecha>=DATE '2017-01-01' AND t.fecha<DATE '2018-01-01' AND s.magnitud>=7
   HAVING count(*)=2 AND max(s.magnitud)=8.2 AND min(t.fecha)=DATE '2017-09-07' AND max(t.fecha)=DATE '2017-09-19'
 ) THEN RAISE EXCEPTION 'Resultado S01 inesperado'; END IF;
 IF (SELECT count(DISTINCT s.id_sismo) FROM fact_impacto_sismos_imputed f JOIN dim_sismos s USING(id_sismo)
 JOIN dim_tiempo t ON t.id_tiempo=f.id_tiempo WHERE t.fecha>=DATE '2017-01-01' AND t.fecha<DATE '2018-01-01' AND s.magnitud>=6) <> 2
 THEN RAISE EXCEPTION 'Control de hechos inesperado'; END IF;
END $$;
SQL
} | run
run < practica9-12/consultas/sismos-analiticas.sql
echo '=== INTEGRACION SISMOS COMPLETA ==='
