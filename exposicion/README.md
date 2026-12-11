# Exposición · Segundo parcial

**13 minutos:** 6 para Semanal Autos, 5 para Sismos y 2 para el manuscrito R3. Propuesta de reparto: Daniel (Autos), Arath (Sismos), ambos (artículo y preguntas). Confirmar participación de todos los integrantes con el equipo.

[Volver al README](../README.md) · [Guía de conexiones y consultas](guia-demostracion.md)

## 1. Pestañas que conviene abrir antes de exponer

| Abrir | Para qué |
|---|---|
| [Semanal Autos](https://semanal-autos.onrender.com/) | Catálogo y registro de un cliente ficticio. |
| [Sismos México: 2017, magnitud ≥ 7](https://sismos-mexico.onrender.com/?anio=2017&magnitud=7.0) | Mostrar dos epicentros y filtros conectados a PostgreSQL. |
| [Observatorio actual](https://danonnninoooo.github.io/Seismic_Data_Geosciences/) | Mostrar la versión R3 y SQL explorer con SQLite. |
| [Neon](https://console.neon.tech/) | Gestor remoto, si se necesita SQL Editor. |
| [RelaX](https://dbis-uibk.github.io/relax/) | Ejecutar álgebra relacional con los grupos del repositorio. |
| [Modelo relacional de Autos](../practica3/proyecto-propio/diagrama-relacional.png) | Claves y relaciones. |
| [Diagramas EER](../diagramas_BD.pdf) | Explicar el diseño. |

Abrir también pgAdmin con ambos servidores registrados. Despertar las instancias gratuitas antes de empezar. No mostrar contraseñas ni datos personales reales.

## Modelo relacional actualizado

[Ver diagrama en GitHub](modelo-relacional.md) · [DBML editable](modelo-relacional.dbml) · [draw.io editable](modelo-relacional.drawio). Basado en las 13 tablas del DDL y las migraciones.

## 2. ¿Dónde está el código que preguntará el profesor?

| Pregunta | Enlace directo |
|---|---|
| ¿Dónde se conecta Autos a PostgreSQL? | [web/app.py: conectar(), líneas 75–86](../web/app.py#L75-L86) |
| ¿Dónde envía el formulario sus datos? | [index.html: submit y fetch, líneas 246–270](../index.html#L246-L270) |
| ¿Dónde se insertan los clientes y teléfonos? | [POST /api/clientes, líneas 181–217](../web/app.py#L181-L217) |
| ¿Dónde se consultan los autos? | [GET /api/vehiculos, líneas 159–179](../web/app.py#L159-L179) |
| ¿Dónde se verifica la conexión? | [GET /api/health, líneas 148–157](../web/app.py#L148-L157) |
| ¿Dónde se configura Docker de Autos? | [Dockerfile](../web/Dockerfile) · [compose](../web/compose.yaml) · [variables de ejemplo](../web/.env.example) |
| ¿Dónde se conecta Sismos? | [PHP, líneas 33–50](https://github.com/Danonnninoooo/Seismic-Data-Visualization-System/blob/render-sismos/src/sismos.php#L33-L50) |
| ¿Dónde se realiza la consulta de Sismos? | [PHP, líneas 51–82](https://github.com/Danonnninoooo/Seismic-Data-Visualization-System/blob/render-sismos/src/sismos.php#L51-L82) |
| ¿Dónde se carga el mapa? | [Leaflet, líneas 373–387](https://github.com/Danonnninoooo/Seismic-Data-Visualization-System/blob/render-sismos/src/sismos.php#L373-L387) |

## 3. Material por bloque

| Bloque | Documentos |
|---|---|
| Registro e integridad | [Esquema](../practica3/sql/esquema.sql) · [Migraciones](../practica4/migraciones/) · [Permisos](../practica4/permisos.md) · [DML y transacciones](../practica5/edicion-de-valores.md) · [Evidencias](../web/evidencias/) |
| Normalización y álgebra de Autos | [1FN a FNBC](../practica6-8/normalizacion.md) · [Álgebra y árboles](../practica6-8/algebra.md) · [SQL](../practica6-8/consultas.sql) · [Grupo RelaX](../practica6-8/grupo-relax.txt) · [Resultados](../practica6-8/resultados-sql.txt) |
| Sismos PostgreSQL | [Consultas, árboles y resultados](../practica6-8/sismos/consultas.md) · [SQL](../practica6-8/sismos/consultas.sql) · [Grupo RelaX](../practica6-8/sismos/grupo-relax.txt) |
| Observatorio R3 | [Tres consultas y árboles](../practica6-8/sismos/observatorio-actual.md) · [Grupo RelaX actual](../practica6-8/sismos/grupo-relax-actual.txt) · [Evidencias](../practica6-8/sismos/evidencias/) |
| Artículo y mejoras | [Análisis R3 y dos propuestas](../practica6-8/sismos/manuscrito-r3.md) · [Manuscrito PDF](https://github.com/gabrielhuav/Seismic_Data_Geosciences/blob/1bfc0e69f7ffa26df5e843d69995e0e07901d7f3/paper/manuscript/out/Seismic_CG_manuscript_R3.pdf) |

## 4. Material anterior

[Presentación del primer parcial](presentacion-del-proyecto.pdf) · [Fichas de artículos](fichas-articulos.md).

La guía de demostración no sustituye la presentación del segundo parcial ni la grabación de respaldo. Prepararlas y comprobarlas antes del turno.
