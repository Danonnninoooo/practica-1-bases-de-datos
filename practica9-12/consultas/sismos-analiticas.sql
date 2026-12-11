\pset pager off
BEGIN READ ONLY;
\echo === S01: RESUMEN ANUAL DEL MAPA, MAGNITUD >= 7, 2017 ===
WITH eventos AS (
 SELECT s.id_sismo,t.anio,t.fecha,s.magnitud
 FROM dim_sismos s JOIN dim_tiempo t ON t.id_tiempo=s.id_sismo
 WHERE t.fecha>=DATE '2017-01-01' AND t.fecha<DATE '2018-01-01' AND s.magnitud>=7
)
SELECT anio,COUNT(*) AS sismos,MAX(magnitud) AS magnitud_maxima,
       MIN(fecha) AS primera_fecha,MAX(fecha) AS ultima_fecha
FROM eventos GROUP BY anio ORDER BY anio;
\echo === S02: SISMOS POR MES EN 2017, ACUMULADO, MAGNITUD >= 7 ===
WITH mensual AS (
 SELECT t.mes,COUNT(*) AS sismos,MAX(s.magnitud) AS maxima
 FROM dim_sismos s JOIN dim_tiempo t ON t.id_tiempo=s.id_sismo
 WHERE t.fecha>=DATE '2017-01-01' AND t.fecha<DATE '2018-01-01' AND s.magnitud>=7
 GROUP BY t.mes
)
SELECT mes,sismos,maxima,SUM(sismos) OVER (ORDER BY mes ROWS UNBOUNDED PRECEDING) AS acumulado
FROM mensual ORDER BY mes;
\echo === S03: CLASIFICACION POR ZONA DE EVENTOS ASOCIADOS A HECHOS EN 2017, MAGNITUD >= 6 ===
WITH zonas AS (
 SELECT z.nom_ent,COUNT(DISTINCT s.id_sismo) AS eventos,MAX(s.magnitud) AS maxima
 FROM fact_impacto_sismos_imputed f JOIN dim_sismos s ON s.id_sismo=f.id_sismo
 JOIN dim_tiempo t ON t.id_tiempo=f.id_tiempo
 JOIN dim_zonas z ON z.id_zonas=f.id_zonas
 WHERE t.fecha>=DATE '2017-01-01' AND t.fecha<DATE '2018-01-01' AND s.magnitud>=6
 GROUP BY z.nom_ent
)
SELECT nom_ent,eventos,maxima,DENSE_RANK() OVER (ORDER BY eventos DESC) AS posicion
FROM zonas ORDER BY posicion,nom_ent;
\echo === CONTROL: EVENTOS DISTINTOS DEL ALMACEN DE HECHOS ===
SELECT COUNT(DISTINCT s.id_sismo) AS eventos_distintos
FROM fact_impacto_sismos_imputed f JOIN dim_sismos s ON s.id_sismo=f.id_sismo
JOIN dim_tiempo t ON t.id_tiempo=f.id_tiempo
WHERE t.fecha>=DATE '2017-01-01' AND t.fecha<DATE '2018-01-01' AND s.magnitud>=6;
COMMIT;
\echo === SISMOS ANALITICAS COMPLETAS ===
