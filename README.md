# Bases de Datos: Renta semanal de vehículos

Instituto Politécnico Nacional, Escuela Superior de Cómputo
Ingeniería en Sistemas Computacionales, Plan 2020 | Grupo 3CV4
Profesor: Gabriel Hurtado Avilés

## Enlaces principales

| Elemento | Dirección |
|---|---|
| Página pública | [Semanal Autos](https://danonnninoooo.github.io/practica-1-bases-de-datos/) · [Aplicación en Render](https://semanal-autos.onrender.com/) |
| Repositorio de prácticas | [Código y pruebas](https://github.com/Danonnninoooo/practica-1-bases-de-datos) |
| Sismos de México | [Mapa de 2017 · M ≥ 7](https://sismos-mexico.onrender.com/?anio=2017&magnitud=7) · [Comparar M ≥ 7 y M ≥ 8](https://danonnninoooo.github.io/practica-1-bases-de-datos/mapas-2017.html) · [Código del mapa](https://github.com/Danonnninoooo/Seismic-Data-Visualization-System/tree/render-sismos) |
| Observatorio | [Catálogos sísmicos](https://danonnninoooo.github.io/Seismic_Data_Geosciences/) |
| Exposición del primer parcial | [Presentación](https://github.com/Danonnninoooo/practica-1-bases-de-datos/blob/main/exposicion/presentacion-del-proyecto.pdf) |

## Equipo de la entrega final

| Integrante | Usuario GitHub | Participación |
|---|---|---|
| [Daniel Patiño Farias](https://github.com/Danonnninoooo) | [@Danonnninoooo](https://github.com/Danonnninoooo) | [Esquema SQL](https://github.com/Danonnninoooo/practica-1-bases-de-datos/commit/386c38ebf61ab73a5a13ae88ebdf3b0908e6ad14), [aplicación web](https://github.com/Danonnninoooo/practica-1-bases-de-datos/commit/b7ab566a8e879640c7c9c83a13f6f8584f299f89), pruebas, documentación y montaje de Sismos. |
| [Arath Sebastian Sanchez Valenzuela](https://github.com/Zuzuuuu2729) | [@Zuzuuuu2729](https://github.com/Zuzuuuu2729) | [Presentación del proyecto](https://github.com/Danonnninoooo/practica-1-bases-de-datos/commit/6254c8a293d204a142daa2d5352647306d1a9062) e [integración de cambios](https://github.com/Danonnninoooo/practica-1-bases-de-datos/pull/5). |

## Proyecto propio

Sistema de renta semanal de autos compactos (March, Versa) con revisión semanal para detectar reparaciones hechas fuera de la empresa.

## Gestor utilizado

PostgreSQL 16 en contenedor Docker, configurado en [entorno/compose.yaml](entorno/compose.yaml).

## Práctica 3: índice

- [esquema.sql](practica3/sql/esquema.sql)
- [pruebas-de-restricciones.sql](practica3/sql/pruebas-de-restricciones.sql)
- [Diagrama relacional](practica3/proyecto-propio/diagrama-relacional.png)
- [Diccionario de datos](practica3/proyecto-propio/diccionario-de-datos.pdf)
- [Inventario, transformación y preservación del significado](practica3/proyecto-propio/Transformacion.pdf)
- [Evidencias](practica3/evidencias)
- Ejercicios 7 y 8 (esquema de Sismos y cambio individual): pendiente.

## Cambios al modelo respecto a la Práctica 1

- Se eliminó EMPRESA (una sola fila, sin sucursales).
- La relación renta pasó a ser la entidad CONTRATO para conservar historial.
- Los subtipos Visual, Mecánica y Fuerza pasaron a la entidad débil INSPECCION.
- Marca, nombre y litros del motor pasaron a MODELO.
- Se agregó la jerarquía EMPLEADO (mecánico / administrativo) y la ternaria reparación.

## Propuestas de mejora

[Análisis del manuscrito R3 y propuestas de validación y cobertura](https://github.com/Danonnninoooo/practica-1-bases-de-datos/blob/main/practica6-8/sismos/manuscrito-r3.md).

## Uso de inteligencia artificial generativa

Se utilizó Claude (Anthropic) como apoyo para: proponer y revisar el modelo EER, redactar el borrador de esquema.sql y del diccionario de datos, y guiar el uso de Git y Docker. Las decisiones de diseño fueron revisadas y ejecutadas por el equipo.

## Bibliografía

Kossmann, J., Papenbrock, T., & Naumann, F. (2022). Data dependencies for query optimization: A survey. *The VLDB Journal, 31*, 1-22. https://doi.org/10.1007/s00778-021-00676-3

Lan, H., Bao, Z., & Peng, Y. (2021). A survey on advancing the DBMS query optimizer: Cardinality estimation, cost model, and plan enumeration. *Data Science and Engineering, 6*, 86-101. https://doi.org/10.1007/s41019-020-00149-7

Perera, R. M., Oetomo, B., Rubinstein, B. I. P., & Borovica-Gajic, R. (2021). DBA bandits: Self-driving index tuning under ad-hoc, analytical workloads with safety guarantees. *2021 IEEE 37th International Conference on Data Engineering (ICDE)*, 600-611. https://doi.org/10.1109/ICDE51399.2021.00058
