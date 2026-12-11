\echo === Q07: ¿Cuántos modelos tienen cilindrada conocida y cuál es su promedio? ===
SELECT COUNT(*) AS modelos,COUNT(litros_motor) AS conocidos,COUNT(*)-COUNT(litros_motor) AS desconocidos,ROUND(AVG(litros_motor),2) AS promedio,MIN(litros_motor) AS minimo,MAX(litros_motor) AS maximo FROM modelo;
