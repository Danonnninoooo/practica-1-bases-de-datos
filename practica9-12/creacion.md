# Parte 2 — Reconstrucción y vistas

## 2.1. Reconstrucción

El script [reconstruir.sh](reconstruir.sh) borra y crea exclusivamente `practica912_lab` en el contenedor local `pg-curso`. No borra `practica45` ni se conecta a Neon. Reutiliza el DDL, migraciones 001–002, roles y cargador anterior, y aplica las migraciones nuevas en orden. Ejecutar dos veces. Guardar el log real de la segunda corrida con los conteos. Las cuentas y roles de PostgreSQL son globales al contenedor; el script reutiliza la política previa y ajusta el destino de GRANT CONNECT/TEMPORARY a la base de laboratorio. No incluye contraseñas.

## 2.2. Vistas

La migración [003](migraciones/003-vistas.sql) añade un reporte de cuatro tablas, una vista de seguridad con datos básicos y una vista actualizable de vehículos. La prueba [03](consultas/03-pruebas-vistas.sql) verifica SELECT, rechazo de lectura directa y UPDATE seguido de ROLLBACK. La vista de seguridad no pretende anonimizar por completo los nombres, solo omite CURP, correo, domicilio y cuenta bancaria. Los permisos solo cambian en la base de laboratorio. PostgreSQL permite actualizar vistas simples de una tabla sin agregaciones ni agrupación, sujeto a permisos y restricciones de la tabla base. La vista de reporte con JOIN no es automáticamente actualizable. La vista de seguridad también es potencialmente actualizable por estructura, pero al rol de consulta solo se concede SELECT.

## Resultados observados de 2.1

El usuario ejecutó dos veces consecutivas `reconstruir.sh` en el contenedor local. Ambas salidas muestran `RECONSTRUCCION COMPLETA` y los mismos conteos de las 13 tablas. La segunda corrida confirma la base `practica912_lab`.

| Tabla | Primera corrida | Segunda corrida |
|---|---:|---:|
| administrativo | 220 | 220 |
| cliente | 240 | 240 |
| cliente_telefono | 240 | 240 |
| contrato | 240 | 240 |
| empleado | 440 | 440 |
| inspeccion | 720 | 720 |
| mecanico | 220 | 220 |
| modelo | 73 | 73 |
| pago_semanal | 960 | 960 |
| refaccion | 240 | 240 |
| reparacion | 240 | 240 |
| revision | 240 | 240 |
| vehiculo | 240 | 240 |

Evidencia observada en la captura de terminal del usuario; archivo `09-reconstruccion-base.png` y log `resultados-reconstruccion.txt` pendientes de incorporar desde el equipo local. La igualdad de conteos no implica por sí sola igualdad de todos los valores.

## Resultados observados de 2.2

La captura de terminal muestra 5 filas en el reporte; el rol usuario_consulta_renta tiene SELECT sobre la vista y no sobre cliente (f/t), se observó SQLSTATE 42501 al consultar la tabla original y 3 filas de la vista. information_schema muestra YES para v_cliente_publico y v_vehiculo_edicion, NO para v_reporte_rentas. La actualización de la vista cambió el vehículo TEST0000000000001 de Gris a Verde y ROLLBACK restauró Gris. La prueba de actualización se ejecutó como postgres. Evidencia 10-pruebas-vistas.png pendiente de subir desde el equipo.

## 2.4. Edición de valores en lote

Se archivan los pagos de contratos cerrados antes del 1 de enero de 2026. Se usa la fecha fija para que el experimento sea reproducible. La migración [004](migraciones/004-historial-pagos.sql) crea una tabla histórica con la misma clave del pago y metadatos de archivo. La [transacción](consultas/04-edicion-lote.sql) toma una copia temporal del conjunto original, inserta desde una consulta, actualiza el indicador de verificación al cotejar los valores, y borra con subconsulta únicamente los pagos copiados y verificados. Se compara el multiconjunto completo de cuatro atributos antes y después mediante EXCEPT ALL, se comprueba que no haya claves duplicadas entre tablas y que no queden candidatos pendientes. Si falla una comprobación, la transacción se revierte. Se confirma con COMMIT exclusivamente en practica912_lab; para volver al conjunto inicial se ejecuta reconstruir.sh antes de las consultas siguientes. El historial no debe confundirse con el pago activo: los reportes históricos de producción tendrían que consultar ambas tablas. No se modifica Neon.

Resultados observados: 960 pagos iniciales, 192 candidatos, INSERT 192, UPDATE 192, DELETE 192; 768 activos y 192 históricos al final. Los cuatro controles (diferencias, claves duplicadas, candidatos pendientes e históricos no verificados) devolvieron cero. COMMIT y ARCHIVO COMPLETO observados. Evidencia 12-edicion-lote.png pendiente de incorporar desde el equipo local.
