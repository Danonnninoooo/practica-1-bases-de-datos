# Prácticas 9–12 | Semanal Autos

## Desarrollo y comprobaciones

Las pruebas se realizan en bases de datos locales, independientes del entorno de producción en Neon.

- [Cálculo relacional](calculo.md): expresiones en cálculo de tuplas y dominios, equivalencias en SQL y álgebra relacional. Comprobación de la división universal en cálculo de tuplas pendiente.
- [Reconstrucción y vistas](creacion.md): dos reconstrucciones de la base local y pruebas de tres vistas.
- [Portabilidad a SQLite](portabilidad.md): esquema y comparación de resultados de cinco consultas en SQLite 3.37.2.
- [Edición en lote](creacion.md#24-edición-de-valores-en-lote): traslado transaccional de pagos históricos con comprobación de conservación de registros.
- [Consultas SQL](consultas.md): 27 consultas del dominio, ejecutadas localmente; revisión de resultados completos pendiente.
- [Rendimiento](rendimiento.md): medición sobre 300 000 vehículos sintéticos, análisis de planes de ejecución, tamaño del índice y costo de inserción.
- [Análisis de sismos](sismos.md): tres consultas agrupadas con funciones de ventana, ejecutadas en la base local.
- [Disparadores](disparadores.md): tres disparadores del proyecto y pruebas de reversión de transacciones.
- [Procedimientos y permisos](procedimientos.md): dos procedimientos y pruebas de restricciones de escritura directa.
- **Universidad:** reconstrucción didáctica del esquema y los datos, comprobación de 21 claves foráneas, cuestionario 21–40 y copia local para las pruebas de disparadores. Los archivos originales de la versión 2027-1 no están disponibles; la reconstrucción no los sustituye como fuente oficial. [Resultados y pruebas](universidad/README.md).

## Integración

Desde la raíz, con Docker Compose y Bash:

```bash
bash practica9-12/integrar-todo.sh
```

La ejecución local terminó correctamente: Semanal Autos conservó 240 contratos y 960 pagos; Universidad obtuvo cero inconsistencias en las seis etapas y restauró 17 inscripciones; Sismos reprodujo sus tres consultas con el subconjunto exportado del almacén. [Salida completa](resultados-integracion-total.txt) · [Captura](evidencias/50-integracion-total.png) · [Evidencias](evidencias/).

El flujo de GitHub Actions ejecuta el mismo comando. Se comprobó previamente la ejecución remota de Semanal Autos; falta confirmar el flujo ampliado.

## Trabajo individual y pendientes

- [Daniel](integrantes/daniel-patino-farias.md): tres consultas y comprobación documentadas; firma y revisión personal pendientes.
- [Arath](integrantes/arath-sebastian-sanchez-valenzuela.md): formato por completar.
- Pendientes: aportaciones restantes de integrantes, cotejo de consultas y resultados, comprobación de división universal en RelaX, ejecución del flujo en Pull Request fallido y exitoso, revisión de otro integrante y fusión. La base oficial de Universidad no se encuentra disponible. El extracto de Sismos no sustituye el almacén completo.

## Herramientas utilizadas

Se utilizó IA generativa como apoyo en la elaboración de código y documentación.
