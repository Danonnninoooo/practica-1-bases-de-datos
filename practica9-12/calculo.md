# Práctica 9 — Cálculo relacional

Grupo de RelaX: [exportado en prácticas 6–8](../practica6-8/grupo-relax.txt). `semanas` es una relación auxiliar de cuatro valores; las demás relaciones son proyecciones sin datos personales. Las expresiones se formulan antes de su traducción a SQL. Todas las variables están ligadas a una relación. Las capturas SQL muestran 60, 8, 36, 48 y 240 filas para las consultas originales, con 0 diferencias en los controles 03–05 y COMMIT. Las capturas TRC 01 y 02 muestran 60 y 8 filas. La nueva consulta 05 sustituye a la anterior solo en el ejercicio 1.1; la división permanece en 1.3. Falta comprobar los conjuntos completos.

## 01. ¿Qué VIN corresponden a vehículos blancos?

**Cálculo de tuplas (TRC)**

```text
{ v.vin | vehiculo(v) and v.color = 'Blanco' }
```

**SQL equivalente**

```sql
SELECT DISTINCT v.vin FROM vehiculo v WHERE v.color = 'Blanco' ORDER BY v.vin;
```

**Comprobación propuesta:** La selección se contrasta con el inventario filtrado por color. El VIN es único.

**Resultado, número de filas y captura TRC:** pendientes de ejecución y comparación de conjuntos.

## 02. ¿Qué marcas distintas existen en el catálogo?

**Cálculo de tuplas (TRC)**

```text
{ m.marca | modelo(m) }
```

**SQL equivalente**

```sql
SELECT DISTINCT m.marca FROM modelo m ORDER BY m.marca;
```

**Comprobación propuesta:** DISTINCT conserva una fila por marca; el conjunto no depende del orden.

**Resultado, número de filas y captura TRC:** pendientes de ejecución y comparación de conjuntos.

## 03. ¿Qué VIN pertenecen a modelos Honda?

**Cálculo de tuplas (TRC)**

```text
{ v.vin | vehiculo(v) and exists m (modelo(m) and m.id_modelo = v.id_modelo and m.marca = 'Honda') }
```

**SQL equivalente**

```sql
SELECT DISTINCT v.vin FROM vehiculo v WHERE EXISTS (SELECT 1 FROM modelo m WHERE m.id_modelo = v.id_modelo AND m.marca = 'Honda') ORDER BY v.vin;
```

**Comprobación propuesta:** Se compara con JOIN entre vehículo y modelo y el filtro de marca.

**Resultado, número de filas y captura TRC:** pendientes de ejecución y comparación de conjuntos.

## 04. ¿Qué contratos cerrados tienen un pago registrado en la semana 4?

**Cálculo de tuplas (TRC)**

```text
{ c.id_contrato | contrato(c) and c.estado = 'CERRADO' and exists p (pago_semanal(p) and p.id_contrato = c.id_contrato and p.num_semana = 4) }
```

**SQL equivalente**

```sql
SELECT DISTINCT c.id_contrato FROM contrato c WHERE c.estado = 'CERRADO' AND EXISTS (SELECT 1 FROM pago_semanal p WHERE p.id_contrato = c.id_contrato AND p.num_semana = 4) ORDER BY c.id_contrato;
```

**Comprobación propuesta:** Se compara con JOIN y las dos condiciones. No presupone que el contrato esté completamente liquidado.

**Resultado, número de filas y captura TRC:** pendientes de ejecución y comparación de conjuntos.

## 05. ¿En qué marcas todos los modelos tienen nombre distinto de Aveo?

**TRC**

```text
{ a.marca | modelo(a) and not exists m (modelo(m) and m.marca = a.marca and m.nombre = 'Aveo') }
```

**SQL equivalente**

```sql
SELECT DISTINCT a.marca FROM modelo a WHERE NOT EXISTS (SELECT 1 FROM modelo m WHERE m.marca = a.marca AND m.nombre = 'Aveo') ORDER BY a.marca;
```

Resultado esperado: 7 marcas. El navegador se bloqueó repetidamente con la división en TRC; esta consulta usa una relación de 73 filas y un solo NOT EXISTS para cumplir el cuantificador universal de 1.1. Ejecución SQL complementaria y evidencia pendientes de verificar.

## 1.2. Cálculo de dominios (consulta 01)

Expresión: `{ <v> | ∃c ∃a ∃m (vehiculo(v,c,a,m) ∧ c = 'Blanco') }`.

En cálculo de dominios las variables v,c,a,m representan valores individuales (VIN, color, año, id_modelo). En el cálculo de tuplas v representa una fila completa y se proyecta v.vin. Los dos expresan el mismo conjunto; para esta consulta es más clara la notación de tuplas por los nombres de atributos. No hay pestaña DRC en RelaX; se entrega razonada.

## 1.3. Una pregunta en tres lenguajes

Se conserva la pregunta original: ¿qué contratos tienen pagos registrados en todas las semanas 1 a 4?

**Cálculo de tuplas (TRC)**

```text
{ p.id_contrato | pago_semanal(p) and not exists s (semanas(s) and not exists q (pago_semanal(q) and q.id_contrato = p.id_contrato and q.num_semana = s.num_semana)) }
```

**SQL equivalente**

```sql
SELECT DISTINCT p.id_contrato FROM pago_semanal p WHERE NOT EXISTS (SELECT 1 FROM (VALUES (1),(2),(3),(4)) AS s(num_semana) WHERE NOT EXISTS (SELECT 1 FROM pago_semanal q WHERE q.id_contrato = p.id_contrato AND q.num_semana = s.num_semana)) ORDER BY p.id_contrato;
```

**Comprobación propuesta:** Se compara con GROUP BY y COUNT(DISTINCT num_semana)=4 después de filtrar las semanas 1 a 4. Es la división de prácticas 6–8.

SQL observado: 240 filas, 0 diferencias frente a GROUP BY. TRC original bloqueó el navegador; falta comprobar su ejecución.


**TRC alternativo para las cuatro semanas fijas (sin cuantificadores anidados):**

```text
{ c.id_contrato | contrato(c) and exists p (pago_semanal(p) and p.id_contrato = c.id_contrato and p.num_semana = 1) and exists q (pago_semanal(q) and q.id_contrato = c.id_contrato and q.num_semana = 2) and exists r (pago_semanal(r) and r.id_contrato = c.id_contrato and r.num_semana = 3) and exists t (pago_semanal(t) and t.id_contrato = c.id_contrato and t.num_semana = 4) }
```

Es equivalente para el grupo semanas={1,2,3,4} y con la FK de pagos a contratos. Su ejecución no está comprobada. Si también bloquea el navegador, se documentará la limitación, sin atribuir resultados no observados.


```text
(π id_contrato,num_semana (pago_semanal)) ÷ semanas
```

En álgebra la expresión especifica operadores que transforman relaciones; en TRC y SQL declaramos la condición que debe satisfacer el resultado, sin imponer el algoritmo físico. El cuantificador universal se expresa como ¬∃s(semanas(s) ∧ ¬∃q(...)); en SQL se usan dos NOT EXISTS. El grupo de referencia anterior dio 240 filas para la división; se debe confirmar nuevamente, no tomarlo como evidencia de esta práctica.

## Ejecución

Desde CMD en la raíz del repositorio:

```cmd
docker exec -i pg-curso psql -U postgres -d practica45 -X -v ON_ERROR_STOP=1 -P pager=off < practica9-12\consultas\00-calculo.sql > practica9-12\resultados-calculo.txt 2>&1
```

El script es de solo lectura. En RelaX, cargar el grupo de 6–8 en Group Editor y ejecutar cada expresión en TRC. Guardar capturas y comparar todas las filas (el orden no es significativo). Si los datos locales difieren del grupo, volver a exportarlo. Registrar también la división en RA.

## Avance observado posteriormente

La consulta universal alternativa devolvió Honda, Hyundai, Kia, Mazda, Nissan, Toyota y Volkswagen en PostgreSQL (7 filas y cero diferencias frente a EXCEPT); el usuario reportó 7 filas en TRC. La división en álgebra relacional devolvió 240 filas, igual que SQL. La división en TRC aún no se ha comprobado por bloqueo del navegador; los conjuntos completos no se han cotejado a partir de exportaciones. Capturas a incorporar desde el equipo local.
