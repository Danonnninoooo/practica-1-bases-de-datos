\echo === Q27: ¿Qué marcas ocupan los primeros lugares por tamaño de flota? ===
SELECT m.marca,COUNT(*) AS unidades,DENSE_RANK() OVER (ORDER BY COUNT(*) DESC) AS posicion FROM vehiculo v JOIN modelo m USING(id_modelo) GROUP BY m.marca ORDER BY posicion,m.marca;
