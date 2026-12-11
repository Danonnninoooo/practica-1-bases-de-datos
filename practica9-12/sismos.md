# Ejercicio 3.4 — Almacén asignado: Sismos

Se utiliza el almacén PostgreSQL del proyecto PHP (no el observatorio SQLite). [DDL original](https://github.com/Danonnninoooo/Seismic-Data-Visualization-System/blob/render-sismos/sql/00-datawarehouse_tables.sql). El [mapa](https://sismos-mexico.onrender.com/) y el [código del filtro](https://github.com/Danonnninoooo/Seismic-Data-Visualization-System/blob/render-sismos/src/sismo.php#L68-L84) relacionan el identificador de sismo y tiempo directamente. Las dos primeras consultas reproducen esa relación y filtran el año 2017 y magnitud mínima 7. El mapa tiene un límite de 500 registros; las consultas no lo tienen. La tercera usa las claves de la tabla de hechos, una población de registros distinta.

- S01: agrupación por año de la dimensión tiempo; contar sismos y obtener la magnitud máxima. Comparar con las tarjetas del mapa para 2017 y magnitud 7. El usuario había observado dos sismos y magnitud máxima 8.2 en la demostración anterior; repetir la comprobación.
- S02: agrupación por mes y acumulado con SUM OVER. El último acumulado debe coincidir con S01, y la máxima magnitud mensual debe coincidir con la anual.
- S03: agrupación por zona de la dimensión de zonas y clasificación con DENSE_RANK. Se cuentan identificadores distintos dentro de cada zona; un mismo sismo puede aparecer en varias zonas. No equivale a un conteo de eventos físicos únicos en todos los catálogos ni a población realmente afectada. Se contrasta con los dos eventos asociados a hechos observados en prácticas 6–8 para magnitud >=6 en 2017 ([resultados anteriores](../practica6-8/sismos/consultas.md)). El control final calcula el total distinto con el filtro de hechos para explicar diferencias respecto al mapa, que no requiere una fila de hechos.

Resultados actuales pendientes de ejecución local y comparación con el tablero. El script es de solo lectura.

```cmd
docker exec -i seismic-data-visualization-system-db-1 psql -U postgres -d datawarehouse -X -v ON_ERROR_STOP=1 -P pager=off < practica9-12\consultas\sismos-analiticas.sql
```
