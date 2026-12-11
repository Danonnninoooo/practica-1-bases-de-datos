# Ejercicio 4.2 — Disparadores de Semanal Autos

Migración [007](migraciones/007-disparadores.sql) y [pruebas](consultas/05-pruebas-triggers.sql). Se usan tres disparadores por fila.

| Disparador | Regla y motivo | Prueba positiva / negativa |
|---|---|---|
| BEFORE pago | Al escribir un pago, no aceptar fecha anterior al inicio del contrato. CHECK no compara filas de otra tabla; FK solo valida existencia. | Semana 5 anterior al inicio se rechaza con 23514; una fecha válida se acepta. |
| AFTER vehículo | Auditar cambios reales del color; CHECK y UNIQUE no escriben un historial. | Gris a Verde registra una fila con usuario, rol y fecha; UPDATE color=color no registra otra. |
| AFTER pago | Guardar el número de pagos operativos por contrato para lectura rápida de listados; CHECK no agrega filas de otra tabla. | Alta, traslado y baja mantienen el contador; cambio de monto no modifica cantidad. |

El contador excluye los pagos archivados. Se inicializa con COUNT y se actualiza con incrementos/decrementos atómicos. Se restringe INSERT/UPDATE directo de esa columna al rol de aplicación; el dueño puede modificarla y debe respetar la regla. El trigger contempla la desaparición del padre por cascada; los cambios de PK y TRUNCATE no se prueban en este ejercicio. La regla de fecha se verifica al escribir pagos; cambiar luego fecha_inicio del contrato no revalida pagos anteriores, por lo que no se afirma una invariante bidireccional. Las funciones con SECURITY DEFINER usan nombres calificados y search_path limitado; el historial distingue usuario de sesión y rol seleccionado. Las pruebas usan SET ROLE desde postgres, no un inicio de sesión independiente.

Una carga de 100 000 filas puede ejecutar cada trigger aplicable 100 000 veces, con costo de búsquedas, escrituras, WAL y bloqueos; el contador puede generar contención entre pagos del mismo contrato. Una alternativa para cargas es un trigger por sentencia con tablas de transición o un proceso controlado de recálculo. El script de pruebas revierte datos de demostración con ROLLBACK; las secuencias pueden avanzar aun al revertir.

La captura 17-pruebas-disparadores muestra traslado (4 y 5 pagos), baja (4 y 4), cero contratos descuadrados, ROLLBACK, color Gris restaurado, cero auditorías persistentes y TRES TRIGGERS COMPROBADOS. El script con ON_ERROR_STOP contiene las comprobaciones de rechazo y auditoría antes de ese marcador; sus mensajes iniciales quedaron fuera de la captura. Se requiere conservar el log completo y la evidencia local.
