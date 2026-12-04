# Modelo relacional actualizado · Semanal Autos

Diagrama de las 13 tablas y 13 claves foráneas declaradas en PostgreSQL. Elaborado a partir de [esquema.sql](../practica3/sql/esquema.sql), [migración 001](../practica4/migraciones/001-dominios.sql) y [migración 002](../practica4/migraciones/002-motores-mx.sql). Es un modelo relacional físico, no sustituye al EER conceptual.

```mermaid
erDiagram
    direction LR
    CLIENTE {
        serial cod_cliente PK
        varchar_60 nombre
        varchar_40 ap_paterno
        varchar_40 ap_materno
        char_18 curp
        varchar_100 correo
        varchar_80 calle
        varchar_60 colonia
        char_5 cp
        varchar_60 municipio
        varchar_20 cuenta_banco
    }
    CLIENTE_TELEFONO {
        int cod_cliente PK, FK
        d_telefono_mx telefono PK
    }
    MODELO {
        serial id_modelo PK
        varchar_30 marca
        varchar_30 nombre
        numeric_2_1 litros_motor
    }
    VEHICULO {
        char_17 vin PK
        varchar_20 color
        smallint anio
        int id_modelo FK
    }
    EMPLEADO {
        serial cod_empleado PK
        varchar_60 nombre
        varchar_40 ap_paterno
        date fecha_ingreso
        varchar_15 tipo
    }
    MECANICO {
        int cod_empleado PK, FK
        varchar_15 tipo FK
        varchar_40 especialidad
        varchar_60 certificacion
    }
    ADMINISTRATIVO {
        int cod_empleado PK, FK
        varchar_15 tipo FK
        varchar_40 area
        varchar_10 turno
    }
    CONTRATO {
        serial id_contrato PK
        int cod_cliente FK
        char_17 vin FK
        date fecha_inicio
        d_monto pago_semanal
        varchar_10 estado
        date fecha_cierre
    }
    PAGO_SEMANAL {
        int id_contrato PK, FK
        smallint num_semana PK
        d_monto monto
        date fecha
    }
    REVISION {
        serial folio PK
        char_17 vin FK
        int cod_empleado FK
        date fecha
        d_calificacion calificacion
        boolean indicio_reparacion_externa
        text observaciones
    }
    INSPECCION {
        int folio PK, FK
        varchar_10 tipo PK
        d_calificacion resultado
        text detalle
    }
    REFACCION {
        serial cod_refaccion PK
        varchar_60 nombre
        numeric_8_2 costo
    }
    REPARACION {
        int cod_empleado PK, FK
        char_17 vin PK, FK
        int cod_refaccion PK, FK
        date fecha PK
        smallint cantidad
        numeric_8_2 costo
    }
    CLIENTE ||--o{ CLIENTE_TELEFONO : "cod_cliente"
    MODELO ||--o{ VEHICULO : "id_modelo"
    EMPLEADO ||--o| MECANICO : "cod_empleado, tipo"
    EMPLEADO ||--o| ADMINISTRATIVO : "cod_empleado, tipo"
    CLIENTE ||--o{ CONTRATO : "cod_cliente"
    VEHICULO ||--o{ CONTRATO : "vin"
    CONTRATO ||--o{ PAGO_SEMANAL : "id_contrato"
    VEHICULO ||--o{ REVISION : "vin"
    MECANICO ||--o{ REVISION : "cod_empleado"
    REVISION ||--o{ INSPECCION : "folio"
    MECANICO ||--o{ REPARACION : "cod_empleado"
    VEHICULO ||--o{ REPARACION : "vin"
    REFACCION ||--o{ REPARACION : "cod_refaccion"
```

## Editar o exportar

- [Archivo DBML](modelo-relacional.dbml): copiar su contenido en [dbdiagram.io](https://dbdiagram.io/d). Permite mover tablas y exportar el diagrama.
- [Archivo editable draw.io](modelo-relacional.drawio): descargar y abrir en [diagrams.net](https://app.diagrams.net/). Exportar como SVG o PDF sin pérdida de nitidez.
- También se puede generar un ERD directamente desde pgAdmin: clic derecho en la base practica45 → Generate ERD (o sobre el esquema public). Esta opción permite mostrar el esquema realmente desplegado en Neon.

**Interpretación:** PK identifica, FK referencia; 1 a 0..N indica que una fila padre puede tener cero o muchas hijas, y cada hija tiene un padre obligatorio. Los subtipos tienen cardinalidad 0..1 por empleado y FK compuesta por código y tipo. El modelo conceptual es disjunto y total; el SQL actual asegura disyunción pero no exige que todo empleado tenga fila en un subtipo. La unicidad de contratos vigentes se implementa con índices parciales (no se debe dibujar una relación histórica 1:1). El SQL conserva CHECK, dominios, índices, valores por defecto y acciones referenciales completas; el gráfico no sustituye el DDL.
