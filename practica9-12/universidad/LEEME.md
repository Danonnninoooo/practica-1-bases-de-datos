# Universidad avanzada — adaptación didáctica

**Origen:** Cuestionario Práctica 5: Integridad referencial y consultas SQL (8 páginas). El DDL y DML originales revisados para 2027-1 no están disponibles. Estos archivos son una reconstrucción sintética, no una copia ni una recuperación de los originales. Las reglas y datos expresamente descritos en el cuestionario orientan el diseño; nombres restantes, asignaciones, atributos y registros no especificados fueron generados. No se garantiza que reproduzca las tablas o restricciones no descritas en el cuestionario. Solicitar aceptación del docente antes de presentarlo como sustitución del material requerido.

## Uso en pgAdmin

1. Seleccionar universidad_avanzada (servidor local).
2. Abrir 01-DDL-reconstruido.sql en Query Tool, ejecutar todo una vez (F5). El archivo impide sobrescribir una base con objetos públicos existentes.
3. Abrir 02-DML-reconstruido.sql y ejecutar todo una vez (F5).
4. Ejecutar SELECT * FROM politicas_integridad ORDER BY tabla, campo_fk; deben existir 21 claves foráneas. La vista consulta el catálogo del gestor.
5. Ejecutar 03-cuestionario-21-40.sql sentencia por sentencia. Conservar evidencias reales, no resultados esperados.
6. Antes de implementar los disparadores del ejercicio 4.1, clonar la base. El valor oficial grupos.inscritos debe permanecer sin recalcular en la base de cuestionario (pregunta 36).

## Validación previa

Se comprobaron las relaciones y las 20 consultas de la segunda parte con una adaptación del esquema a SQLite en memoria. No se ejecutó el DDL PostgreSQL ni se validó todavía la vista del catálogo en PostgreSQL; la ejecución local en pgAdmin es indispensable. Las 20 consultas reproducen los resultados esperados que figuran en el cuestionario, por construcción. Esto no constituye evidencia del conjunto original. Las preguntas 1–20 y el experimento d de la práctica 5.1 aún requieren pruebas; el detalle original del experimento d no está disponible.

La reconstrucción incluye 14 tablas y una vista de políticas. Las políticas no explícitas en el cuestionario se infirieron y deben contrastarse con el DDL original si se recupera. En particular, eliminar P001 podría quedar bloqueado por su proyecto de investigación, aunque estudiantes.tutor_dni tenga SET NULL; la política de una sola FK no garantiza que todo el DELETE pueda ejecutarse.
