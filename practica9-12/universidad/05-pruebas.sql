BEGIN;
DO $$ BEGIN
 IF current_database() <> 'universidad_disparadores' THEN RAISE EXCEPTION 'Base de datos incorrecta'; END IF;
END $$;
CREATE TEMP VIEW verificar_inscritos AS SELECT
 (SELECT COUNT(*) FROM inscripciones) AS total_inscripciones,
 (SELECT COUNT(*) FROM grupos g WHERE g.inscritos <> (SELECT COUNT(*) FROM inscripciones i WHERE i.id_grupo=g.id_grupo)) AS inconsistencias;
CREATE TEMP TABLE resultados_pruebas(orden integer,prueba text,total_inscripciones bigint,inconsistencias bigint);
INSERT INTO resultados_pruebas SELECT 1,'Estado inicial',* FROM verificar_inscritos;
INSERT INTO inscripciones(matricula_estudiante,id_grupo) VALUES ('2023-001',2);
INSERT INTO resultados_pruebas SELECT 2,'Alta de inscripcion',* FROM verificar_inscritos;
UPDATE inscripciones SET id_grupo=4 WHERE matricula_estudiante='2023-001' AND id_grupo=2;
INSERT INTO resultados_pruebas SELECT 3,'Cambio de grupo',* FROM verificar_inscritos;
DELETE FROM inscripciones WHERE matricula_estudiante='2023-001' AND id_grupo=4;
INSERT INTO resultados_pruebas SELECT 4,'Baja de inscripcion',* FROM verificar_inscritos;
DO $$ BEGIN
 DELETE FROM estudiantes WHERE matricula='2022-001';
 RAISE EXCEPTION 'Se esperaba un rechazo por clave foranea';
EXCEPTION WHEN foreign_key_violation THEN
 RAISE NOTICE 'Eliminacion rechazada correctamente';
END $$;
INSERT INTO resultados_pruebas SELECT 5,'Eliminacion restringida',* FROM verificar_inscritos;
DELETE FROM estudiantes WHERE matricula='2022-005';
INSERT INTO resultados_pruebas SELECT 6,'Eliminacion en cascada',* FROM verificar_inscritos;
DO $$ BEGIN
 IF EXISTS(SELECT 1 FROM resultados_pruebas WHERE inconsistencias<>0) OR
 (SELECT array_agg(total_inscripciones ORDER BY orden) FROM resultados_pruebas) IS DISTINCT FROM ARRAY[17,18,18,17,17,15]::bigint[] THEN
 RAISE EXCEPTION 'Fallo en los disparadores o conteos'; END IF;
END $$;
SELECT prueba,total_inscripciones,inconsistencias FROM resultados_pruebas ORDER BY orden;
ROLLBACK;
SELECT COUNT(*) AS inscripciones_restauradas FROM inscripciones;
