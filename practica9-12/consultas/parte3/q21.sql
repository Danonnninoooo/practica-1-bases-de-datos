\echo === Q21: ¿Cuántos modelos distintos de cada marca están representados en la flota? ===
SELECT t.marca,COUNT(*) AS modelos_en_flota FROM (SELECT DISTINCT m.marca,m.id_modelo FROM vehiculo v JOIN modelo m USING(id_modelo)) t GROUP BY t.marca ORDER BY t.marca;
