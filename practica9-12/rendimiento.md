# Ejercicio 3.3 — Rendimiento

Se adapta Q04 (vehículos blancos o azules de 2020 a 2022) a una tabla auxiliar de 300 000 vehículos sintéticos. Se conserva la forma de la consulta y se asignan modelos existentes. Para estudiar un filtro selectivo, el 2% del conjunto se genera blanco o azul; no representa una distribución de colores observada en el mundo real. La PK de VIN existe en ambas fases; "sin índice" significa sin el índice compuesto experimental. No se fuerza el plan del optimizador.

Las migraciones 005 y 006 crean la tabla y el índice B-tree sobre (color,anio). El script reinicia únicamente la tabla auxiliar, ejecuta ANALYZE y obtiene EXPLAIN (ANALYZE, BUFFERS) con y sin índice. Se mide también el tamaño en bytes y dos inserciones equivalentes de 50 000 filas, cada una revertida mediante ROLLBACK. Entre ambas fases se ejecuta VACUUM (ANALYZE) para limpiar las filas revertidas. La consulta por id_modelo no coincide con las columnas indexadas. Los tiempos son sensibles a la caché, hardware y estado del servidor; esta comparación de una medición por fase es ilustrativa, no una garantía general. EXPLAIN es una extensión del gestor.

## Ejecución

```cmd
"C:\Program Files\Git\bin\bash.exe" practica9-12/ejecutar-rendimiento.sh > practica9-12\resultados-rendimiento.txt 2>&1
```

## Resultados medidos

Pendientes de ejecutar. Registrar los planes completos, tiempos de consulta antes/después, cociente tiempo antes / tiempo después, operador utilizado, tamaño del índice y tiempos de INSERT antes/después. Verificar que las filas finales sean 300 000 y que ambas consultas de filtro devuelvan el mismo conteo. El log de terminal es la evidencia primaria.
