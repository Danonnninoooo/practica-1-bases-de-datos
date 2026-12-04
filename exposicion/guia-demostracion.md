# Guía rápida · Demostración y preguntas

## Semanal Autos — 6 minutos

1. Abrir la [web](https://semanal-autos.onrender.com/). Mostrar catálogo y filtrar una marca.
2. Registrar un cliente con **Rellenar datos ficticios** y anotar el código devuelto.
3. En pgAdmin conectado a **Neon**, ejecutar (reemplazar 2 por el código nuevo):

```sql
SELECT c.cod_cliente, c.nombre, c.ap_paterno, c.ap_materno, c.correo,
       t.telefono
FROM cliente c
JOIN cliente_telefono t ON t.cod_cliente = c.cod_cliente
WHERE c.cod_cliente = 2;
```

El código 2 corresponde al ensayo remoto anterior; no utilizarlo para fingir que se creó un cliente nuevo.

**Conexión:** [web/app.py#L75-L86](../web/app.py#L75-L86). Python usa psycopg y variables de entorno. El navegador manda JSON a Flask por POST; el backend valida e inserta en cliente y cliente_telefono dentro de una transacción. Si una inserción falla, se revierte el conjunto. [Código del registro](../web/app.py#L181-L217).

**Consulta representativa:**

```sql
SELECT v.vin, m.marca, m.nombre
FROM vehiculo v JOIN modelo m ON v.id_modelo = m.id_modelo
WHERE v.vin = 'TEST0000000000001';
```

Resultado observado: Chevrolet Aveo, una fila. En [RelaX](https://dbis-uibk.github.io/relax/) cargar [grupo-relax.txt](../practica6-8/grupo-relax.txt). Expresión: π vin, marca, nombre (σ vin = 'TEST0000000000001' (vehiculo ⋈ modelo)). Árbol: reunión por id_modelo → selección → proyección. Ver [álgebra](../practica6-8/algebra.md).

**Normalización:** vin → id_modelo, color, anio; id_modelo → marca, nombre, litros_motor. La dependencia transitiva de la relación ampliada viola 3FN; separar modelo y vehiculo elimina esa dependencia. Bajo las dependencias consideradas y con cilindrada conocida se comprueba FNBC en esas relaciones, no automáticamente en las 13 tablas. [Detalle](../practica6-8/normalizacion.md).

## Sismos — 5 minutos

Abrir el [mapa rojo](https://sismos-mexico.onrender.com/?anio=2017&magnitud=7.0): se observaron dos sismos. PHP usa pg_connect y consultas parametrizadas. [Conexión y SQL](https://github.com/Danonnninoooo/Seismic-Data-Visualization-System/blob/d4608c461eed228b2c3715ae6cc7bce26e3f8dd6/src/sismos.php#L33-L82). La interfaz muestra hasta 500 filas. La capa de población fue retirada de la interfaz; no se borraron las tablas.

En pgAdmin, conectado a datawarehouse de Neon, demostrar:

```sql
SELECT current_database(), current_user;
SELECT COUNT(*) FROM dim_sismos;
SELECT s.magnitud, t.fecha, s.profundidad
FROM dim_sismos s
JOIN dim_tiempo t ON s.id_sismo = t.id_tiempo
WHERE EXTRACT(YEAR FROM t.fecha) = 2017
  AND s.magnitud >= 7
ORDER BY s.magnitud DESC
LIMIT 500;
```

La última consulta reproduce el filtro y reunión directa del mapa, proyectando tres campos. No confundirla con las consultas históricas de la tabla de hechos. El JOIN directo por igualdad de identificadores se conserva del prototipo; su correspondencia semántica completa no ha sido auditada.

Después abrir el [observatorio actualizado](https://danonnninoooo.github.io/Seismic_Data_Geosciences/). Usa SQLite en el navegador, no Neon. Mantener selección de los cuatro catálogos, sin agrupación de copias exactas. En SQL explorer:

```sql
SELECT DISTINCT record_key, year, mag
FROM records WHERE year = 2017 AND mag >= 6
ORDER BY record_key;

SELECT DISTINCT r.record_key, c.label
FROM records r JOIN catalogs c ON r.catalogue_id = c.catalogue_id
WHERE r.year = 2017 AND r.mag >= 6 ORDER BY r.record_key;

SELECT year, COUNT(*) AS cantidad FROM records
WHERE year BETWEEN 2017 AND 2025 AND mag BETWEEN 5.9 AND 10
GROUP BY year ORDER BY year;
```

Ejecutar una consulta a la vez. Resultados documentados: 10, 10 y 9 filas. En RelaX cargar [grupo actual](../practica6-8/sismos/grupo-relax-actual.txt); [expresiones y árboles](../practica6-8/sismos/observatorio-actual.md). Es un conteo de registros fuente, no de eventos únicos.

**Incidencia resuelta:** CARTO exigía una clave API; se sustituyó por OpenStreetMap manteniendo atribución y se simplificaron los filtros.

## Manuscrito — 2 minutos

Consultar [análisis R3](../practica6-8/sismos/manuscrito-r3.md). El estudio compara agrupaciones de sismos entre catálogos y usa un árbol KD para agilizar la búsqueda de antecedentes. Los autores reportan 5.92 s frente a 524.04 s en el ensayo indicado; el equipo no reprodujo ese benchmark. Propuestas: validar identidades entre catálogos y auditar cobertura y tipos de magnitud. Explicar cómo se medirían, no presentarlas como implementadas.

## Preguntas rápidas

- **¿Render y Neon son lo mismo?** No. Render ejecuta el backend; Neon aloja PostgreSQL.
- **¿Dónde están las contraseñas?** En variables de entorno del servidor. No se muestran en GitHub, el HTML ni las capturas.
- **¿Qué es PK/FK?** PK identifica una fila; FK referencia una clave válida de otra tabla.
- **¿Qué hace JOIN?** Relaciona filas mediante una condición; WHERE filtra, SELECT proyecta, GROUP BY agrupa.
- **¿Por qué una transacción?** Evita dejar al cliente sin teléfono si falla una inserción.
- **¿Qué diferencia hay entre los sistemas de Sismos?** El mapa rojo usa PostgreSQL remoto; el observatorio actual usa SQLite dentro del navegador.
- **¿Funcionan 24/7?** Están publicados sin depender de la computadora; los planes gratuitos pueden entrar en reposo. No se garantiza ejecución continua.
- **¿Dónde están pruebas y código?** [Índice de exposición](README.md).

## Antes del turno

Comprobar el acceso a ambos sitios y gestores; tener consultas y diagramas abiertos. Guardar capturas remotas y una grabación de respaldo. Probar con Docker detenido y volver a arrancarlo si se necesita mostrar el entorno local. Confirmar revisión y fusión del PR, participación de todos y materiales del segundo parcial. Reconocer las herramientas utilizadas y explicar el código con palabras propias.
