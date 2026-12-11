# Restricciones de dominio de Sismos — práctica 4

Base datawarehouse, esquema public, almacén PostgreSQL original. Script: [06-dominios-sismos.sql](06-dominios-sismos.sql).

## Inventario observado

Cuatro PK (una por dimensión) y cuatro FK en fact_impacto_sismos_imputed. No se observaron CHECK declarados en las tablas del inventario.

| Tabla | Columnas obligatorias | Columnas que admiten NULL |
|---|---:|---:|
| dim_economia | 1 | 8 |
| dim_sismos | 1 | 7 |
| dim_tiempo | 1 | 6 |
| dim_zonas | 1 | 5 |
| fact_impacto_sismos_imputed | 0 | 9 |

## Propuestas y pruebas

Se crearon copias temporales de dim_sismos y dim_tiempo, con 319592 filas cada una. Se agregaron restricciones CHECK con NOT VALID, se validaron las filas existentes y se intentaron insertar valores incorrectos.

| Restricción | Regla | Justificación | Fuera de rango / nulos observados | Valor rechazado |
|---|---|---|---|---|
| ck_latitud_propuesta | latitud BETWEEN -90 AND 90 | Coordenada geográfica válida | 0 / 0 | 91 |
| ck_longitud_propuesta | longitud BETWEEN -180 AND 180 | Coordenada geográfica válida | 0 / 0 | -181 |
| ck_mes_propuesta | mes BETWEEN 1 AND 12 | Mes calendario válido | 0 / 0 | 13 |

Las tres restricciones devolvieron convalidated = true. Los tres intentos inválidos fueron rechazados con SQLSTATE 23514, identificando la restricción correspondiente. Un CHECK de rango no impide NULL por sí solo; si los valores fueran obligatorios se requeriría además NOT NULL. El ROLLBACK final descartó las copias y los cambios; el esquema original se conserva intacto. Estas pruebas demuestran compatibilidad con los datos existentes, no la adopción permanente de las restricciones.

Evidencia: [43](evidencias/43-sismos-restricciones-dominio.png), comprobada en captura local, pendiente de subir.
