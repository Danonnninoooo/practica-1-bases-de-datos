\echo === Q10: ¿Qué mecánicos realizaron al menos dos revisiones con calificación de 10 o más? ===
SELECT cod_empleado,COUNT(*) AS revisiones FROM revision WHERE calificacion>=10 GROUP BY cod_empleado HAVING COUNT(*)>=2 ORDER BY cod_empleado;
