# Ejercicio 3.3 — Rendimiento

Se adapta Q04 (vehículos blancos o azules de 2020 a 2022) a una tabla auxiliar de 300 000 vehículos sintéticos. Se conserva la forma de la consulta y se asignan modelos existentes. Para estudiar un filtro selectivo, el 2% del conjunto se genera blanco o azul; no representa una distribución de colores observada en el mundo real. La PK de VIN existe en ambas fases; "sin índice" significa sin el índice compuesto experimental. No se fuerza el plan del optimizador.

Las migraciones 005 y 006 crean la tabla y el índice B-tree sobre (color,anio). El script reinicia únicamente la tabla auxiliar, ejecuta ANALYZE y obtiene EXPLAIN (ANALYZE, BUFFERS) con y sin índice. Se mide también el tamaño en bytes y dos inserciones equivalentes de 50 000 filas, cada una revertida mediante ROLLBACK. Entre ambas fases se ejecuta VACUUM (ANALYZE) para limpiar las filas revertidas. La consulta por id_modelo no coincide con las columnas indexadas. Los tiempos son sensibles a la caché, hardware y estado del servidor; esta comparación de una medición por fase es ilustrativa, no una garantía general. EXPLAIN es una extensión del gestor.

## Ejecución

```cmd
"C:\Program Files\Git\bin\bash.exe" practica9-12/ejecutar-rendimiento.sh > practica9-12\resultados-rendimiento.txt 2>&1
```

## Resultados medidos

La captura 14-rendimiento-indices muestra RENDIMIENTO COMPLETO y los siguientes tiempos reales:

| Medición | Tiempo (ms) | Operador |
|---|---:|---|
| Q04 sin índice compuesto | 31.166 | Parallel Seq Scan |
| Q04 con índice compuesto | 7.697 | Bitmap Index Scan + Bitmap Heap Scan |
| Filtro por id_modelo | 16.030 | Parallel Seq Scan en vehiculo_rendimiento |
| INSERT 50 000 sin índice compuesto | 964.967 | — |
| INSERT 50 000 con índice compuesto | 778.987 | — |

Mejora observada: 31.166 / 7.697 = 4.049 veces; reducción del tiempo 75.30%. El plan con índice muestra 2571 filas. El plan paralelo sin índice muestra 1286 filas por loop (promedio redondeado), por lo que el conteo exacto se debe recuperar de la salida de COUNT(*).

La segunda inserción fue 19.27% más rápida en esta medición. Esto no demuestra que el índice reduzca el costo de escribir: las dos mediciones son secuenciales, con posibles diferencias de caché, limpieza y estado de páginas. Mantener un índice requiere trabajo y espacio adicionales. La consulta por id_modelo no usa el índice compuesto de color y año; sí usa la PK de modelo para resolver su subconsulta.

La captura 15-tamano-indice confirma 300 000 filas iniciales y finales, tabla de 17 MB, índice de 2 113 536 bytes (2064 kB) y 2571 coincidencias en ambas fases. Pendiente anexar el log completo con EXPLAIN ANALYZE desde el equipo local.
