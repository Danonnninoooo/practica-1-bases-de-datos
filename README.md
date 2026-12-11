# Semanal Autos | Bases de Datos

[![Integración prácticas 9-12](https://github.com/Danonnninoooo/practica-1-bases-de-datos/actions/workflows/practicas9-12.yml/badge.svg?branch=practica9-12)](https://github.com/Danonnninoooo/practica-1-bases-de-datos/actions/workflows/practicas9-12.yml)

## Prácticas 9–12 / Practices 9–12

Run the integration suite for Semanal Autos, Universidad and Sismos from the repository root (Docker Compose and Bash required):

```bash
bash practica9-12/integrar-todo.sh
```

The command uses an isolated PostgreSQL container and does not connect to Neon. Universidad uses reconstructed teaching data; Sismos uses a filtered extract of the original warehouse. Generative AI was used to assist with code and documentation. [Documentación y avances](practica9-12/README.md).

**Instituto Politécnico Nacional · Escuela Superior de Cómputo (ESCOM)**  
Ingeniería en Sistemas Computacionales · Plan 2020 · Grupo 3CV4  
Profesor: Gabriel Hurtado Avilés · Semestre 2027-1

Sistema de renta semanal de vehículos: administración de clientes, vehículos, contratos, pagos y mantenimiento. Proyecto asignado: visualización y consulta de datos sísmicos de México.

---

## Acceso rápido · Segundo parcial

| Proyecto | Aplicación | Código y documentación |
|---|---|---|
| **Semanal Autos** | [Abrir aplicación en Render](https://semanal-autos.onrender.com/) | [Backend Flask](web/app.py) · [Montaje](web/README.md) |
| **Sismos México** | [Abrir mapa en Render](https://sismos-mexico.onrender.com/) | [Fork PHP/PostgreSQL](https://github.com/Danonnninoooo/Seismic-Data-Visualization-System/tree/render-sismos) · [Consultas](practica6-8/sismos/consultas.md) |
| **Observatorio sísmico R3** | [Abrir observatorio en GitHub Pages](https://danonnninoooo.github.io/Seismic_Data_Geosciences/) | [Fork actualizado](https://github.com/Danonnninoooo/Seismic_Data_Geosciences) · [Montaje y SQL/RelaX](practica6-8/sismos/observatorio-actual.md) |

### [→ ABRIR ÍNDICE DE EXPOSICIÓN](exposicion/README.md)

Conexiones al gestor, consultas listas para ejecutar, diagramas, normalización, árboles y análisis del manuscrito. [Evidencias de Autos](web/evidencias/) · [Evidencias de Sismos](practica6-8/sismos/evidencias/).

La aplicación de Autos requiere las credenciales de demostración entregadas por el equipo de forma privada. Usar solo datos ficticios. Los servicios gratuitos pueden suspenderse por inactividad; no se garantiza disponibilidad continua.

## Organización de las prácticas

| Carpeta | Contenido |
|---|---|
| [practica1](practica1/) | Ejercicios de modelado E-R y enlaces a diagramas. |
| [practica3](practica3/) | [Esquema DDL](practica3/sql/esquema.sql), [modelo relacional](practica3/proyecto-propio/diagrama-relacional.png), [diccionario](practica3/proyecto-propio/diccionario-de-datos.pdf), [transformación](practica3/proyecto-propio/Transformacion.pdf). |
| [practica4](practica4/) | [Dominios](practica4/dominios.md), [fuentes](practica4/fuente.md), [migraciones](practica4/migraciones/), [carga](practica4/poblar/poblar.sh), [permisos](practica4/permisos.md), [pruebas](practica4/pruebas-dominio.md), [dominios de Sismos](practica4/dominios-sismos.md). |
| [practica5](practica5/) | [Referencias](practica5/referencias.md), [DML](practica5/edicion-de-valores.md), [auditoría](practica5/auditoria-integridad.md), [prueba individual](practica5/individual/daniel-patino-farias.md), [integridad de Sismos](practica5/sismos-integridad.md). |
| [practica6-8](practica6-8/) | [Normalización](practica6-8/normalizacion.md), [álgebra](practica6-8/algebra.md), [SQL](practica6-8/consultas.sql), [RelaX](practica6-8/grupo-relax.txt), [Sismos y R3](practica6-8/sismos/). |
| [practica9-12](practica9-12/) | Consultas, disparadores, procedimientos, rendimiento e integración automática. |
| [web](web/) | Aplicación Flask, Dockerfile, configuración y evidencias. |
| [exposicion](exposicion/) | Índice para la defensa y materiales de exposición. |
| [entorno](entorno/) | Configuración del entorno Docker local. |

## Modelo relacional actualizado

[Diagrama navegable en GitHub](exposicion/modelo-relacional.md) · [DBML para dbdiagram.io](exposicion/modelo-relacional.dbml) · [Editable draw.io](exposicion/modelo-relacional.drawio). Se conserva el diagrama original como antecedente.

## Arquitectura y datos

```text
Semanal Autos: navegador → Render (Python / Flask) → Neon (PostgreSQL 16)
Sismos México: navegador → Render (PHP / Apache) → Neon (PostgreSQL 17)
Observatorio R3: GitHub Pages → JavaScript / SQLite en el navegador
```

| Base | Datos comprobados |
|---|---|
| practica45 | 13 tablas; 73 modelos y 240 vehículos; registro remoto de un cliente ficticio comprobado. |
| datawarehouse | 319 592 filas en dim_sismos; 196 576 en la tabla de hechos. |
| Observatorio R3 | 287 936 registros fuente en cuatro catálogos; no necesariamente eventos físicos únicos. |

La fuente de modelos es NHTSA/vPIC; los vehículos, identificadores y clientes de demostración son sintéticos. [Fuente](practica4/fuente.md) · [Cilindradas documentadas](practica4/motores-mx.md).

### Diseño y reglas del negocio

- [Diagramas EER (PDF)](diagramas_BD.pdf) y [modelo relacional](practica3/proyecto-propio/diagrama-relacional.png).
- Un cliente y un vehículo no pueden tener simultáneamente más de un contrato vigente.
- Los pagos semanales e inspecciones dependen de sus respectivas entidades padre.
- Se separan modelo y vehículo para evitar repetir marca, nombre y cilindrada.
- La aplicación trabaja con roles específicos; las contraseñas remotas se configuran en Render, no en el código.

## Integrantes

| Integrante | GitHub | Aportaciones registradas previamente |
|---|---|---|
| Daniel Patiño Farias | [Danonnninoooo](https://github.com/Danonnninoooo) | Modelo, esquema, pruebas, documentación, landing y montaje de Sismos. |
| Arath Sebastian Sanchez Valenzuela | [Zuzuuuu2729](https://github.com/Zuzuuuu2729) | Presentación, revisión y fusión de Pull Requests. |
| Alejandro Rivas Ramirez | [AlejandrRrz](https://github.com/AlejandrRrz) | Aportaciones pendientes de precisar por el equipo. |

## Referencias y entrega

- [Manuscrito R3 y dos propuestas de mejora](practica6-8/sismos/manuscrito-r3.md).
- [Presentación del primer parcial](exposicion/presentacion-del-proyecto.pdf) y [fichas de artículos](exposicion/fichas-articulos.md).
- [Landing original en GitHub Pages](https://danonnninoooo.github.io/practica-1-bases-de-datos/).
- [Pull Request de integración #9](https://github.com/Danonnninoooo/practica-1-bases-de-datos/pull/9).

**Cierre pendiente:** subir evidencias remotas restantes, verificar ambas aplicaciones con Docker detenido, confirmar revisión/fusión de cambios, preparar grabación de respaldo y verificar aportaciones reales y presentación del segundo parcial. No se afirma que todos los requisitos de cada práctica estén concluidos.

