\echo === Q08: ¿Qué marcas tienen al menos 30 vehículos? ===
SELECT m.marca,COUNT(*) AS unidades FROM vehiculo v JOIN modelo m USING(id_modelo) GROUP BY m.marca HAVING COUNT(*)>=30 ORDER BY unidades DESC,m.marca;
