# Parte 2 — Reconstrucción y vistas

## 2.1. Reconstrucción

El script [reconstruir.sh](reconstruir.sh) borra y crea exclusivamente `practica912_lab` en el contenedor local `pg-curso`. No borra `practica45` ni se conecta a Neon. Reutiliza el DDL, migraciones 001–002, roles y cargador anterior, y aplica las migraciones nuevas en orden. Ejecutar dos veces. Guardar el log real de la segunda corrida con los conteos. Las cuentas y roles de PostgreSQL son globales al contenedor; el script reutiliza la política previa y ajusta el destino de GRANT CONNECT/TEMPORARY a la base de laboratorio. No incluye contraseñas.

## 2.2. Vistas

La migración [003](migraciones/003-vistas.sql) añade un reporte de cuatro tablas, una vista de seguridad con datos básicos y una vista actualizable de vehículos. La prueba [03](consultas/03-pruebas-vistas.sql) verifica SELECT, rechazo de lectura directa y UPDATE seguido de ROLLBACK. La vista de seguridad no pretende anonimizar por completo los nombres, solo omite CURP, correo, domicilio y cuenta bancaria. Los permisos solo cambian en la base de laboratorio. PostgreSQL permite actualizar vistas simples de una tabla sin agregaciones ni agrupación, sujeto a permisos y restricciones de la tabla base. La vista de reporte con JOIN no es automáticamente actualizable. La vista de seguridad también es potencialmente actualizable por estructura, pero al rol de consulta solo se concede SELECT.

Resultados de reconstrucción y pruebas: pendientes de ejecución local.
