# Ejercicio 2.3 — Portabilidad PostgreSQL a SQLite

SQLite es uno de los gestores permitidos por la práctica. Se eligió porque Python incluye el motor y no requiere levantar otro servidor. El script importa las 13 tablas de la base local de laboratorio en una base SQLite en memoria, valida claves foráneas e integridad y ejecuta las cinco consultas de cálculo relacional en ambos motores. Compara conjuntos completos, no solamente conteos. No modifica PostgreSQL. No se guarda el contenido de clientes en el repositorio.

## Cambios de sintaxis y semántica

| Elemento | PostgreSQL | SQLite | Clasificación |
|---|---|---|---|
| Identificadores | SERIAL | INTEGER PRIMARY KEY | SERIAL y el alias de rowid de SQLite son propios de cada gestor; no equivale a la secuencia de PostgreSQL. |
| Texto de longitud fija/variable | CHAR/VARCHAR | TEXT | Tipos SQL frente a afinidad SQLite; se conservan controles de formato importantes, no todos los límites de longitud. |
| Fecha | DATE | TEXT ISO YYYY-MM-DD | DATE es estándar; SQLite no tiene un tipo fecha dedicado. No se garantiza la misma validación de fechas. |
| Booleano | BOOLEAN | INTEGER con CHECK | BOOLEAN estándar; representación 0/1 de SQLite. |
| Números | NUMERIC(p,s), SMALLINT | NUMERIC, INTEGER | Afinidad SQLite; no garantiza precisión decimal fija ni los mismos límites de rango. |
| Dominios | CREATE DOMAIN | CHECK por columna | Dominio SQL estándar no soportado por SQLite. |
| Regex | Operador ~ | REGEXP registrado en Python | Extensiones propias, requiere el script para registrar la función. |
| Unicidad con nulos | UNIQUE NULLS NOT DISTINCT | UNIQUE y un índice parcial para valores nulos | Sintaxis de PG frente a solución con índices parciales. |
| Un solo contrato vigente | Índice único parcial | Índice único parcial | Extensión disponible en ambos. |
| FK y acciones | FOREIGN KEY, CASCADE, RESTRICT | Misma sintaxis; PRAGMA foreign_keys=ON | FK estándar; PRAGMA es específico de SQLite. |
| Vistas | CREATE VIEW; algunas actualizables | CREATE VIEW; lectura por defecto | CREATE VIEW estándar; UPDATE en SQLite requiere INSTEAD OF trigger. |
| Roles y GRANT | Roles de servidor | No hay GRANT/REVOKE por tabla | No se porta la política de permisos: SQLite depende de acceso al archivo/proceso. |
| Consultas | DISTINCT, EXISTS, NOT EXISTS, ORDER BY | Misma sintaxis | SQL estándar; se comparan conjuntos para no depender de collation. |
| Concatenación | || | || | Ambos usan concatenación; no trasladar sin revisar a MySQL/MariaDB. |

El propósito es portar el esquema y comprobar consultas, no afirmar equivalencia completa de tipos, permisos ni restricciones ante todas las entradas posibles.

## Ejecución

Desde CMD en raíz del repositorio, con Docker activo y practica912_lab reconstruida:

```cmd
py -3 practica9-12\portabilidad\comparar.py
```

Si el lanzador py no existe, usar python en su lugar, siempre que Python 3 esté instalado.

## Resultados observados

En SQLite 3.37.2, la ejecución local completó la carga de las 13 tablas con los mismos conteos que PostgreSQL, 13 claves foráneas, cero violaciones y `integrity_check=ok`.

| Consulta | PostgreSQL | SQLite | Diferencias |
|---|---:|---:|---:|
| Vehículos blancos | 60 | 60 | 0 |
| Marcas distintas | 8 | 8 | 0 |
| Vehículos Honda | 36 | 36 | 0 |
| Contratos cerrados con pago semana 4 | 48 | 48 | 0 |
| Marcas sin Aveo | 7 | 7 | 0 |

La primera ejecución falló por un escape incorrecto del patrón de correo; una corrección intermedia duplicó contenido. El commit 1523e49 restauró el esquema y corrigió el patrón. La captura del usuario muestra PORTABILIDAD COMPLETA. Evidencia 11-portabilidad-sqlite.png pendiente de subir desde el equipo local. La comparación corresponde a las 13 tablas originales y migraciones hasta 003; no a las tablas auxiliares incorporadas posteriormente.
