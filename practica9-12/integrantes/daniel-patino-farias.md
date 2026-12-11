# Consultas individuales — Daniel Patiño Farias

Base de pruebas: `practica912_lab` (PostgreSQL). Resultados observados en pgAdmin. 

## 1. ¿Qué modelos Mazda tienen motor de 2 litros o más?

```sql
SELECT nombre, litros_motor
FROM modelo
WHERE marca = 'Mazda' AND litros_motor >= 2
ORDER BY litros_motor, nombre;
```

Álgebra relacional: `π_{nombre, litros_motor}(σ_{marca='Mazda' ∧ litros_motor≥2}(modelo))`.

Resultado observado: 6 filas.

| Modelo | Litros |
|---|---:|
| CX-3 | 2.0 |
| CX-30 | 2.5 |
| CX-5 | 2.5 |
| CX-9 | 2.5 |
| Mazda3 | 2.5 |
| Mazda6 | 2.5 |

La selección filtra la marca y cilindrada; la proyección conserva las dos columnas solicitadas. Los valores corresponden al catálogo de prueba, no a todas las versiones comerciales. Evidencia: [43](../evidencias/43-individual-consulta-01.png).

## 2. ¿Qué colores de vehículos aparecen en contratos cerrados?

```sql
SELECT DISTINCT v.color
FROM vehiculo v JOIN contrato c ON c.vin = v.vin
WHERE c.estado = 'CERRADO'
ORDER BY v.color;
```

Álgebra relacional: `π_{v.color}(vehiculo v ⋈_{v.vin=c.vin} σ_{c.estado='CERRADO'}(contrato c))`.

Resultado observado: 4 filas (Azul, Blanco, Gris, Negro). La reunión relaciona cada contrato con su vehículo y DISTINCT elimina colores repetidos. Evidencia: [44](../evidencias/44-individual-consulta-02.png).

## 3. ¿Qué contratos vigentes tienen al menos un pago superior a 2500 pesos?

```sql
SELECT c.id_contrato, c.vin
FROM contrato c
WHERE c.estado = 'VIGENTE'
AND EXISTS (
    SELECT 1 FROM pago_semanal p
    WHERE p.id_contrato = c.id_contrato AND p.monto > 2500
)
ORDER BY c.id_contrato;
```

Álgebra relacional: `π_{c.id_contrato,c.vin}(σ_{c.estado='VIGENTE'}(contrato c) ⋈_{c.id_contrato=p.id_contrato} σ_{p.monto>2500}(pago_semanal p))`.

Resultado observado: 0 filas. EXISTS es una subconsulta correlacionada porque utiliza el identificador del contrato de la consulta exterior. No multiplica contratos cuando existen varios pagos coincidentes. Comprobación independiente: el pago máximo de los contratos vigentes fue de 2500.00 pesos y hubo 0 pagos superiores a ese monto. Evidencia: [45](../evidencias/45-individual-consulta-03.png).

Las expresiones de álgebra usan semántica de conjuntos; el orden de presentación de SQL no forma parte del álgebra clásica. Evidencias locales pendientes de subir.

## Comprobación de la tercera consulta

```sql
SELECT MAX(p.monto) AS pago_maximo,
       COUNT(*) FILTER (WHERE p.monto > 2500) AS pagos_superiores
FROM pago_semanal p
JOIN contrato c ON c.id_contrato = p.id_contrato
WHERE c.estado = 'VIGENTE';
```

Resultado observado: una fila, pago_maximo = 2500.00 y pagos_superiores = 0. El operador > no incluye pagos iguales a 2500. Evidencia: [46](../evidencias/46-individual-verificacion.png).

## Explicación del disparador

El disparador de pagos sirve para evitar que se registre un pago con una fecha anterior al inicio del contrato. Antes de guardar o modificar el pago, la función consulta la fecha de inicio del contrato correspondiente y la compara con la fecha del pago. Si el pago es anterior, se rechaza la operación y se muestra un mensaje de error. Si la fecha es válida, la operación continúa normalmente.

Se utiliza un disparador BEFORE por fila porque interesa revisar cada pago antes de almacenarlo. Una clave foránea solamente asegura que el contrato exista y un CHECK de PostgreSQL no permite consultar otra tabla para realizar esta comparación. De esta manera, la validación no depende de que la aplicación la implemente. Esta regla se aplica al escribir pagos; no revalida automáticamente pagos previos cuando se cambia la fecha de inicio de un contrato.

[Disparadores del proyecto](../disparadores.md) · [Migración 007](../migraciones/007-disparadores.sql).

**Integrante:** Daniel Patiño Farias

**Firma:** __________________________
