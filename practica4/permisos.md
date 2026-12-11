# Roles y permisos — renta semanal de vehículos

## 1. Propósito de cada rol

| Rol | Usuario de inicio de sesión | Uso |
|---|---|---|
| `rol_app_renta` | `usuario_app_renta` | Carga masiva y operaciones de la aplicación; lectura/escritura sobre las tablas de renta. No puede crear tablas permanentes. |
| `rol_consulta_renta` | `usuario_consulta_renta` | Consultar registros sin cambiarlos; solo `SELECT`. |
| `rol_admin_renta` | `usuario_admin_renta` | Administración de datos, secuencias y creación de objetos nuevos en el esquema público. No es un superusuario; alterar objetos preexistentes requiere ser su propietario. |

**Implementación:** `practica4/permisos/00-crear-roles.sql`; crea roles y usuarios si no existen y aplica los `GRANT` sin incluir contraseñas.

**Antes de ejecutar la carga**, desde CMD situado en la raíz del repositorio, inicializar los permisos con:

```cmd
docker exec -i pg-curso psql -U postgres -d practica45 -X -v ON_ERROR_STOP=1 < practica4\permisos\00-crear-roles.sql
```

La conexión usada por el script de carga es el socket PostgreSQL **dentro** del contenedor Docker; el usuario predeterminado es `usuario_app_renta`, no `postgres`.

**Contraseñas:** No se almacenan en Git. Para permitir conexiones por red del backend, debe asignarse una contraseña al usuario de aplicación con `\password usuario_app_renta` desde una sesión interactiva de `psql` como administrador. Nunca copiar esa contraseña a un archivo versionado ni a una captura.

## 2. Matriz de permisos

Todos los permisos son sobre `public`. I = INSERT; S = SELECT; U = UPDATE; D = DELETE; T = TRUNCATE; R = REFERENCES; G = TRIGGER.

| Tablas | App | Consulta | Administración |
|---|---|---|---|
| cliente, cliente_telefono | S/I/U/D | S | S/I/U/D/T/R/G |
| modelo, vehiculo | S/I/U/D | S | S/I/U/D/T/R/G |
| empleado, mecanico, administrativo | S/I/U/D | S | S/I/U/D/T/R/G |
| contrato, pago_semanal | S/I/U/D | S | S/I/U/D/T/R/G |
| revision, inspeccion | S/I/U/D | S | S/I/U/D/T/R/G |
| refaccion, reparacion | S/I/U/D | S | S/I/U/D/T/R/G |

- `rol_app_renta` también tiene `USAGE`/`SELECT` sobre secuencias y `TEMP` sobre la base, necesarios para claves `SERIAL` y tablas temporales de carga.
- `rol_consulta_renta` no tiene `INSERT`, `UPDATE` ni `DELETE`.
- `rol_admin_renta` tiene además `CREATE` en el esquema público y permisos de secuencias.

La aplicación y el cargador comparten el rol de aplicación durante esta práctica porque el cargador usa todas las tablas. Al crear un servicio web real conviene separar un usuario con permisos mínimos solo sobre las tablas que utiliza ese servicio.

## 3. Pruebas ejecutadas

Script: [01-pruebas-roles.sql](permisos/01-pruebas-roles.sql). Se ejecutó en practica45 mediante postgres y SET LOCAL ROLE para probar los permisos efectivos de cada usuario.

| Usuario | Operación permitida observada | Operación denegada observada |
|---|---|---|
| Aplicación | SELECT (73 modelos), INSERT de modelo -980001, UPDATE de cilindrada a 2.0 y DELETE de la fila de prueba | CREATE TABLE permanente: SQLSTATE 42501, permission denied for schema public |
| Consulta | SELECT (73 modelos) | UPDATE: SQLSTATE 42501, permission denied for table modelo |
| Administración | CREATE TABLE propia, INSERT, SELECT y DROP | ALTER TABLE modelo: SQLSTATE 42501, must be owner of table modelo |

La matriz de permisos efectivos devolvió 39 filas (13 tablas por tres usuarios). El script terminó con ROLLBACK y FIN: NO QUEDAN CAMBIOS. Estas pruebas demuestran permisos efectivos, no verifican por sí mismas la autenticación por contraseña. No se cambió la configuración de roles.

En la prueba anterior de REVOKE y GRANT se retiró SELECT sobre modelo al rol de consulta; la consulta fue rechazada y, después de restaurar el permiso, devolvió 73 modelos. También se comprobó UPDATE denegado con una conexión directa del usuario de consulta.

Evidencias: [04](evidencias/04-pruebas-permisos.png), [05](evidencias/05-prueba-revoke.png), [42 parte 1](evidencias/42-pruebas-roles-parte1.png), [42 parte 2](evidencias/42-pruebas-roles-parte2.png). El final de la ejecución de roles aparece también al inicio de la [evidencia 43](evidencias/43-sismos-restricciones-dominio.png). Las capturas 42 y 43 fueron observadas localmente y están pendientes de subir.

## 4. Actualización para prácticas 9–12 (solo practica912_lab)

Las migraciones 003, 007 y 008 se aplican después de la carga. La matriz anterior sigue describiendo practica45, no Neon ni la base de laboratorio actualizada.

| Objeto | Aplicación | Consulta | Administración |
|---|---|---|---|
| cliente | S/I/U/D | Sin SELECT directo | Permisos originales |
| v_cliente_publico | Sin concesión nueva | S | Propietario; sin concesión nueva al rol |
| contrato | S/I columnas originales; U excepto id_contrato y pagos_registrados; sin D | S | Permisos originales |
| pago_semanal | S; sin I/U/D/T | S | Permisos originales |
| auditoria_color | Sin acceso directo | Sin acceso directo | S |
| registrar_renta y cerrar_renta | EXECUTE | Sin EXECUTE | EXECUTE |

El dueño de los objetos sigue teniendo sus permisos implícitos. Los restantes permisos no se modifican en 008. Pruebas locales pendientes: [procedimientos](../practica9-12/procedimientos.md).

La prueba de 008 terminó localmente con PROCEDIMIENTOS Y PERMISOS COMPROBADOS y restauró 240 contratos y 960 pagos; las aserciones del script comprobaron la denegación de escritura directa y la llamada permitida. Falta incorporar evidencia completa.
