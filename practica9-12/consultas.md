# Ejercicio 3.1 — Consultas SQL sobre Semanal Autos

Las 27 consultas se ejecutan sobre la carga base reconstruida de `practica912_lab`, antes de archivar pagos. La ejecución local terminó con COMMIT y 27 CONSULTAS COMPLETAS. Los conteos Q03–Q27 se transcriben de la captura. Q01–Q02 y los valores completos deben recuperarse del log; las comprobaciones propuestas aún no se han ejecutado todas. El archivo `resultados-consultas.txt` conservará la salida íntegra de psql (incluye cada pregunta y número de filas).

## Q01. ¿Qué combinaciones de marca y nombre ofrece el catálogo?

**Categoría:** Proyección. [Archivo SQL](consultas/parte3/q01.sql).

```sql
SELECT DISTINCT marca,nombre FROM modelo ORDER BY marca,nombre;
```

**Comprobación propuesta:** Comparar con GROUP BY marca,nombre; no se repite una combinación.

**Resultado observado y filas:** ejecución terminada; conteo fuera de la captura, pendiente de leer log.

## Q02. ¿Qué combinaciones de año y color tienen los vehículos?

**Categoría:** Proyección. [Archivo SQL](consultas/parte3/q02.sql).

```sql
SELECT DISTINCT anio,color FROM vehiculo ORDER BY anio DESC,color;
```

**Comprobación propuesta:** Comparar con GROUP BY anio,color; como máximo 7 años por 4 colores.

**Resultado observado y filas:** ejecución terminada; conteo fuera de la captura, pendiente de leer log.

## Q03. ¿Qué modelos Chevrolet comienzan con la letra C?

**Categoría:** Condiciones. [Archivo SQL](consultas/parte3/q03.sql).

```sql
SELECT id_modelo,marca,nombre FROM modelo WHERE marca='Chevrolet' AND nombre LIKE 'C%' ORDER BY nombre,id_modelo;
```

**Comprobación propuesta:** Verificar marca y prefijo en cada fila.

**Resultado observado y filas:** 2 filas según captura local. Valores completos en el log local pendiente de incorporar.

## Q04. ¿Qué vehículos de 2020 a 2022 son blancos o azules?

**Categoría:** Condiciones. [Archivo SQL](consultas/parte3/q04.sql).

```sql
SELECT vin,anio,color FROM vehiculo WHERE anio BETWEEN 2020 AND 2022 AND color IN ('Blanco','Azul') ORDER BY anio,vin;
```

**Comprobación propuesta:** Comprobar ambos límites inclusivos y los dos colores.

**Resultado observado y filas:** 52 filas según captura local. Valores completos en el log local pendiente de incorporar.

## Q05. ¿Qué modelos no tienen cilindrada registrada?

**Categoría:** Condiciones. [Archivo SQL](consultas/parte3/q05.sql).

```sql
SELECT id_modelo,marca,nombre FROM modelo WHERE litros_motor IS NULL ORDER BY marca,nombre,id_modelo;
```

**Comprobación propuesta:** COUNT(*) menos COUNT(litros_motor) debe coincidir con el número de filas.

**Resultado observado y filas:** 5 filas según captura local. Valores completos en el log local pendiente de incorporar.

## Q06. ¿Cuánto se cobró y cuál fue el pago promedio, mínimo y máximo?

**Categoría:** Agregadas. [Archivo SQL](consultas/parte3/q06.sql).

```sql
SELECT COUNT(*) AS pagos,SUM(monto) AS total,ROUND(AVG(monto),2) AS promedio,MIN(monto) AS minimo,MAX(monto) AS maximo FROM pago_semanal;
```

**Comprobación propuesta:** 960 pagos; comparar SUM con el total agrupado por contrato. Los montos son NOT NULL.

**Resultado observado y filas:** 1 fila según captura local. Valores completos en el log local pendiente de incorporar.

## Q07. ¿Cuántos modelos tienen cilindrada conocida y cuál es su promedio?

**Categoría:** Agregadas. [Archivo SQL](consultas/parte3/q07.sql).

```sql
SELECT COUNT(*) AS modelos,COUNT(litros_motor) AS conocidos,COUNT(*)-COUNT(litros_motor) AS desconocidos,ROUND(AVG(litros_motor),2) AS promedio,MIN(litros_motor) AS minimo,MAX(litros_motor) AS maximo FROM modelo;
```

**Comprobación propuesta:** COUNT(columna), AVG, MIN y MAX ignoran NULL; conocidos más desconocidos son 73.

**Resultado observado y filas:** 1 fila según captura local. Valores completos en el log local pendiente de incorporar.

## Q08. ¿Qué marcas tienen al menos 30 vehículos?

**Categoría:** Agrupación. [Archivo SQL](consultas/parte3/q08.sql).

```sql
SELECT m.marca,COUNT(*) AS unidades FROM vehiculo v JOIN modelo m USING(id_modelo) GROUP BY m.marca HAVING COUNT(*)>=30 ORDER BY unidades DESC,m.marca;
```

**Comprobación propuesta:** Sumar unidades por marca antes de HAVING y comprobar el umbral.

**Resultado observado y filas:** 4 filas según captura local. Valores completos en el log local pendiente de incorporar.

## Q09. ¿Qué contratos tienen al menos 9000 pesos registrados en pagos?

**Categoría:** Agrupación. [Archivo SQL](consultas/parte3/q09.sql).

```sql
SELECT id_contrato,SUM(monto) AS total FROM pago_semanal GROUP BY id_contrato HAVING SUM(monto)>=9000 ORDER BY id_contrato;
```

**Comprobación propuesta:** Cuatro pagos por contrato, cada monto de al menos 2300; WHERE filtra filas, HAVING grupos.

**Resultado observado y filas:** 240 filas según captura local. Valores completos en el log local pendiente de incorporar.

## Q10. ¿Qué mecánicos realizaron al menos dos revisiones con calificación de 10 o más?

**Categoría:** Agrupación. [Archivo SQL](consultas/parte3/q10.sql).

```sql
SELECT cod_empleado,COUNT(*) AS revisiones FROM revision WHERE calificacion>=10 GROUP BY cod_empleado HAVING COUNT(*)>=2 ORDER BY cod_empleado;
```

**Comprobación propuesta:** WHERE filtra calificaciones; HAVING exige dos revisiones por mecánico.

**Resultado observado y filas:** 20 filas según captura local. Valores completos en el log local pendiente de incorporar.

## Q11. ¿Qué marca y modelo corresponde a cada VIN?

**Categoría:** Reuniones. [Archivo SQL](consultas/parte3/q11.sql).

```sql
SELECT v.vin,m.marca,m.nombre FROM vehiculo v INNER JOIN modelo m USING(id_modelo) ORDER BY v.vin;
```

**Comprobación propuesta:** La FK obligatoria garantiza una coincidencia por vehículo: 240 filas.

**Resultado observado y filas:** 240 filas según captura local. Valores completos en el log local pendiente de incorporar.

## Q12. ¿Qué vehículos tienen o no contrato vigente?

**Categoría:** Reuniones. [Archivo SQL](consultas/parte3/q12.sql).

```sql
SELECT v.vin,c.id_contrato AS contrato_vigente FROM vehiculo v LEFT JOIN contrato c ON c.vin=v.vin AND c.estado='VIGENTE' ORDER BY v.vin;
```

**Comprobación propuesta:** 240 filas; 48 con NULL. INNER JOIN perdería esos 48 vehículos.

**Resultado observado y filas:** 240 filas según captura local. Valores completos en el log local pendiente de incorporar.

## Q13. ¿Qué pares de vehículos comparten modelo y color?

**Categoría:** Reuniones. [Archivo SQL](consultas/parte3/q13.sql).

```sql
SELECT a.vin AS vin_a,b.vin AS vin_b,a.id_modelo,a.color FROM vehiculo a JOIN vehiculo b ON a.id_modelo=b.id_modelo AND a.color=b.color AND a.vin<b.vin ORDER BY a.vin,b.vin;
```

**Comprobación propuesta:** La desigualdad evita autopares y pares invertidos; un resultado vacío también es válido.

**Resultado observado y filas:** 0 filas según captura local. Valores completos en el log local pendiente de incorporar.

## Q14. ¿Qué contrato, cliente y modelo corresponden a cada renta?

**Categoría:** Reuniones. [Archivo SQL](consultas/parte3/q14.sql).

```sql
SELECT c.id_contrato,cl.cod_cliente,v.vin,m.marca,m.nombre FROM contrato c JOIN cliente cl USING(cod_cliente) JOIN vehiculo v USING(vin) JOIN modelo m USING(id_modelo) ORDER BY c.id_contrato;
```

**Comprobación propuesta:** Las tres FK obligatorias preservan los 240 contratos.

**Resultado observado y filas:** 240 filas según captura local. Valores completos en el log local pendiente de incorporar.

## Q15. ¿Qué vehículos tienen revisión o reparación registrada?

**Categoría:** Conjuntos. [Archivo SQL](consultas/parte3/q15.sql).

```sql
SELECT vin FROM revision UNION SELECT vin FROM reparacion ORDER BY vin;
```

**Comprobación propuesta:** UNION elimina duplicados; comparar con DISTINCT sobre UNION ALL.

**Resultado observado y filas:** 240 filas según captura local. Valores completos en el log local pendiente de incorporar.

## Q16. ¿Qué vehículos no tienen contrato vigente?

**Categoría:** Conjuntos. [Archivo SQL](consultas/parte3/q16.sql).

```sql
SELECT vin FROM vehiculo EXCEPT SELECT vin FROM contrato WHERE estado='VIGENTE' ORDER BY vin;
```

**Comprobación propuesta:** 240 menos 192 vigentes son 48; comparar con LEFT JOIN IS NULL.

**Resultado observado y filas:** 48 filas según captura local. Valores completos en el log local pendiente de incorporar.

## Q17. ¿Qué contratos tienen pagos por encima del monto promedio de todos los pagos?

**Categoría:** Subconsultas WHERE. [Archivo SQL](consultas/parte3/q17.sql).

```sql
SELECT DISTINCT id_contrato FROM pago_semanal WHERE monto>(SELECT AVG(monto) FROM pago_semanal) ORDER BY id_contrato;
```

**Comprobación propuesta:** La subconsulta escalar devuelve un promedio; cada contrato listado tiene al menos un pago superior.

**Resultado observado y filas:** 96 filas según captura local. Valores completos en el log local pendiente de incorporar.

## Q18. ¿Qué vehículos pertenecen a modelos Honda o Toyota?

**Categoría:** Subconsultas WHERE. [Archivo SQL](consultas/parte3/q18.sql).

```sql
SELECT vin,id_modelo FROM vehiculo WHERE id_modelo IN (SELECT id_modelo FROM modelo WHERE marca IN ('Honda','Toyota')) ORDER BY vin;
```

**Comprobación propuesta:** Comparar con JOIN y filtro de marcas.

**Resultado observado y filas:** 66 filas según captura local. Valores completos en el log local pendiente de incorporar.

## Q19. ¿Qué refacciones cuestan más que todos los precios de refacciones menores a 200 pesos?

**Categoría:** Subconsultas WHERE. [Archivo SQL](consultas/parte3/q19.sql).

```sql
SELECT cod_refaccion,nombre,costo FROM refaccion WHERE costo>ALL (SELECT costo FROM refaccion WHERE costo<200) ORDER BY costo,cod_refaccion;
```

**Comprobación propuesta:** Comparar con el máximo del conjunto de referencia, que no es vacío en la carga.

**Resultado observado y filas:** 192 filas según captura local. Valores completos en el log local pendiente de incorporar.

## Q20. ¿Cuál es el promedio del total pagado por contrato?

**Categoría:** Subconsultas FROM. [Archivo SQL](consultas/parte3/q20.sql).

```sql
SELECT ROUND(AVG(t.total),2) AS promedio_por_contrato FROM (SELECT id_contrato,SUM(monto) AS total FROM pago_semanal GROUP BY id_contrato) t;
```

**Comprobación propuesta:** Comparar SUM de todos los pagos dividido entre el número de contratos con pagos.

**Resultado observado y filas:** 1 fila según captura local. Valores completos en el log local pendiente de incorporar.

## Q21. ¿Cuántos modelos distintos de cada marca están representados en la flota?

**Categoría:** Subconsultas FROM. [Archivo SQL](consultas/parte3/q21.sql).

```sql
SELECT t.marca,COUNT(*) AS modelos_en_flota FROM (SELECT DISTINCT m.marca,m.id_modelo FROM vehiculo v JOIN modelo m USING(id_modelo)) t GROUP BY t.marca ORDER BY t.marca;
```

**Comprobación propuesta:** Comparar COUNT(DISTINCT m.id_modelo) por marca.

**Resultado observado y filas:** 8 filas según captura local. Valores completos en el log local pendiente de incorporar.

## Q22. ¿Qué vehículos tienen indicios de reparación externa en alguna revisión?

**Categoría:** Correlacionadas. [Archivo SQL](consultas/parte3/q22.sql).

```sql
SELECT v.vin FROM vehiculo v WHERE EXISTS (SELECT 1 FROM revision r WHERE r.vin=v.vin AND r.indicio_reparacion_externa) ORDER BY v.vin;
```

**Comprobación propuesta:** Comparar con DISTINCT vin de revision filtrada por el indicador.

**Resultado observado y filas:** 18 filas según captura local. Valores completos en el log local pendiente de incorporar.

## Q23. ¿Qué vehículos carecen de una revisión registrada?

**Categoría:** Correlacionadas. [Archivo SQL](consultas/parte3/q23.sql).

```sql
SELECT v.vin FROM vehiculo v WHERE NOT EXISTS (SELECT 1 FROM revision r WHERE r.vin=v.vin) ORDER BY v.vin;
```

**Comprobación propuesta:** En la carga inicial todos tienen revisión; 0 filas es el resultado esperado.

**Resultado observado y filas:** 0 filas según captura local. Valores completos en el log local pendiente de incorporar.

## Q24. ¿Qué contratos tienen pagos para todas las semanas 1 a 4?

**Categoría:** Correlacionadas. [Archivo SQL](consultas/parte3/q24.sql).

```sql
SELECT c.id_contrato FROM contrato c WHERE NOT EXISTS (SELECT 1 FROM generate_series(1,4) AS s(semana) WHERE NOT EXISTS (SELECT 1 FROM pago_semanal p WHERE p.id_contrato=c.id_contrato AND p.num_semana=s.semana)) ORDER BY c.id_contrato;
```

**Comprobación propuesta:** Comparar con GROUP BY y COUNT(DISTINCT num_semana)=4 filtrando semanas 1 a 4.

**Resultado observado y filas:** 240 filas según captura local. Valores completos en el log local pendiente de incorporar.

## Q25. ¿Cuánto se ha pagado por marca de vehículo?

**Categoría:** Analíticas. [Archivo SQL](consultas/parte3/q25.sql).

```sql
WITH totales AS (SELECT id_contrato,SUM(monto) AS total FROM pago_semanal GROUP BY id_contrato) SELECT m.marca,SUM(t.total) AS cobrado FROM totales t JOIN contrato c USING(id_contrato) JOIN vehiculo v USING(vin) JOIN modelo m USING(id_modelo) GROUP BY m.marca ORDER BY cobrado DESC,m.marca;
```

**Comprobación propuesta:** La suma de cobrado por marca debe ser igual al total de pagos.

**Resultado observado y filas:** 8 filas según captura local. Valores completos en el log local pendiente de incorporar.

## Q26. ¿Cómo se acumulan los pagos por semana dentro de cada contrato?

**Categoría:** Analíticas. [Archivo SQL](consultas/parte3/q26.sql).

```sql
SELECT id_contrato,num_semana,monto,SUM(monto) OVER (PARTITION BY id_contrato ORDER BY num_semana ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS acumulado FROM pago_semanal ORDER BY id_contrato,num_semana;
```

**Comprobación propuesta:** El acumulado de la semana 4 coincide con SUM(monto) de cada contrato; 960 filas.

**Resultado observado y filas:** 960 filas según captura local. Valores completos en el log local pendiente de incorporar.

## Q27. ¿Qué marcas ocupan los primeros lugares por tamaño de flota?

**Categoría:** Analíticas. [Archivo SQL](consultas/parte3/q27.sql).

```sql
SELECT m.marca,COUNT(*) AS unidades,DENSE_RANK() OVER (ORDER BY COUNT(*) DESC) AS posicion FROM vehiculo v JOIN modelo m USING(id_modelo) GROUP BY m.marca ORDER BY posicion,m.marca;
```

**Comprobación propuesta:** La suma de unidades es 240; marcas empatadas comparten posición.

**Resultado observado y filas:** 8 filas según captura local. Valores completos en el log local pendiente de incorporar.

