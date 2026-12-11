# Universidad — cuestionario y disparadores

Adaptación didáctica con datos reconstruidos a partir del cuestionario, no los archivos oficiales revisados de 2027-1. La base de preguntas conserva los inscritos almacenados; las pruebas de disparadores se realizan en otra base con contadores recalculados.

## Resultados comprobados del ejercicio 4.1

| Operación | Inscripciones | Inconsistencias |
|---|---:|---:|
| Inicial | 17 | 0 |
| Alta | 18 | 0 |
| Cambio de grupo | 18 | 0 |
| Baja | 17 | 0 |
| Eliminación restringida | 17 | 0 |
| Eliminación en cascada | 15 | 0 |

La eliminación de 2022-001 se rechaza por integridad referencial. La eliminación de 2022-005 borra dos inscripciones y los disparadores AFTER mantienen los contadores. Se ejecutó ROLLBACK. Un CHECK no puede calcular un conteo de otra tabla; por eso se utiliza un disparador por fila. Las pruebas no cubren TRUNCATE ni escrituras directas sobre el contador.

[Evidencia de recálculo](../evidencias/40-universidad-recalculo-inscritos.png) · [Creación](../evidencias/41-universidad-creacion-disparadores.png) · [Pruebas](../evidencias/42-universidad-pruebas-disparadores.png).

[Cuestionario 21–40](../cuestionario-21-40.sql) (ejecutable en psql). Las capturas 20–39 se guardaron localmente y se publicaron; las respuestas 31–33 requieren cotejar las capturas con las consultas corregidas. No se afirma que los resultados sintéticos correspondan a la base oficial.
