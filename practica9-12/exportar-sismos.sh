#!/usr/bin/env bash
# Exportación de solo lectura de las columnas y filas usadas por S01-S03.
set -euo pipefail
cd "$(dirname "$0")/.."
export MSYS_NO_PATHCONV=1
mkdir -p practica9-12/sismos/datos
out=practica9-12/sismos/datos
c=seismic-data-visualization-system-db-1
mapa="SELECT s.id_sismo,t.id_tiempo FROM dim_sismos s JOIN dim_tiempo t ON t.id_tiempo=s.id_sismo WHERE t.fecha>=DATE '2017-01-01' AND t.fecha<DATE '2018-01-01' AND s.magnitud>=7"
hechos="SELECT f.id_sismo,f.id_tiempo,f.id_zonas FROM fact_impacto_sismos_imputed f JOIN dim_sismos s ON s.id_sismo=f.id_sismo JOIN dim_tiempo t ON t.id_tiempo=f.id_tiempo WHERE t.fecha>=DATE '2017-01-01' AND t.fecha<DATE '2018-01-01' AND s.magnitud>=6"
exportar() {
  local archivo="$1" consulta="$2"
  docker exec -i -e PGCLIENTENCODING=UTF8 "$c" psql -X -qAt -v ON_ERROR_STOP=1 -U postgres -d datawarehouse -c "COPY ($consulta) TO STDOUT WITH (FORMAT csv, HEADER true)" > "$out/$archivo.csv.tmp"
  mv "$out/$archivo.csv.tmp" "$out/$archivo.csv"
}
exportar dim_sismos "SELECT id_sismo,magnitud FROM dim_sismos WHERE id_sismo IN (SELECT id_sismo FROM ($mapa) m UNION SELECT id_sismo FROM ($hechos) h) ORDER BY id_sismo"
exportar dim_tiempo "SELECT id_tiempo,fecha,anio,mes FROM dim_tiempo WHERE id_tiempo IN (SELECT id_tiempo FROM ($mapa) m UNION SELECT id_tiempo FROM ($hechos) h) ORDER BY id_tiempo"
exportar dim_zonas "SELECT id_zonas,nom_ent FROM dim_zonas WHERE id_zonas IN (SELECT id_zonas FROM ($hechos) h) ORDER BY id_zonas"
exportar fact_impacto_sismos_imputed "$hechos ORDER BY f.id_sismo,f.id_tiempo,f.id_zonas"
wc -l "$out/"*.csv
echo '=== EXPORTACION SISMOS COMPLETA ==='
