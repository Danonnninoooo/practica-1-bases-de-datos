-- Ejecutar en universidad_avanzada, ANTES de recalcular grupos.inscritos.
-- Adaptacion: los resultados son de la carga reconstruida, no de la base original.
-- Para evidencias individuales, seleccionar una sentencia y pulsar F5 en pgAdmin.
-- 21. Nombre completo de profesores y departamento.
\echo 21. Nombre completo de profesores y departamento.
SELECT CONCAT(p.nombre,' ',p.apellido) AS profesor,d.nombre AS departamento FROM profesores p LEFT JOIN departamentos d USING(id_departamento) ORDER BY p.apellido,p.dni;
-- 22. Estudiantes inscritos en Ciencias de la Computación.
\echo 22. Estudiantes inscritos en Ciencias de la Computación.
SELECT COUNT(DISTINCT i.matricula_estudiante) AS estudiantes FROM inscripciones i JOIN grupos g USING(id_grupo) JOIN asignaturas a ON a.codigo=g.codigo_asignatura JOIN departamentos d ON d.id_departamento=a.id_departamento WHERE d.nombre='Ciencias de la Computación';
-- 23. Asignaturas y prerrequisitos.
\echo 23. Asignaturas y prerrequisitos.
SELECT a.codigo,a.nombre AS asignatura,pr.codigo AS cod_prereq,pr.nombre AS prerequisito FROM prerequisitos p JOIN asignaturas a ON a.codigo=p.asignatura JOIN asignaturas pr ON pr.codigo=p.prerequisito ORDER BY a.codigo,pr.codigo;
-- 24. Profesores TIT con grupos en 2024-1.
\echo 24. Profesores TIT con grupos en 2024-1.
SELECT COUNT(DISTINCT p.dni) AS profesores_tit FROM profesores p JOIN grupos g ON g.dni_profesor=p.dni WHERE p.categoria='TIT' AND g.semestre='2024-1';
-- 25. Estudiantes con tutor de Matemáticas.
\echo 25. Estudiantes con tutor de Matemáticas.
SELECT COUNT(*) AS estudiantes FROM estudiantes e JOIN profesores p ON p.dni=e.tutor_dni JOIN departamentos d ON d.id_departamento=p.id_departamento WHERE d.nombre='Matemáticas';
-- 26. Salario más alto (incluye empates).
\echo 26. Salario más alto (incluye empates).
SELECT nombre,apellido,salario FROM profesores WHERE salario=(SELECT MAX(salario) FROM profesores) ORDER BY dni;
-- 27. Profesores por encima del salario promedio.
\echo 27. Profesores por encima del salario promedio.
SELECT COUNT(*) AS profesores FROM profesores WHERE salario>(SELECT AVG(salario) FROM profesores);
-- 28. Estudiante con promedio más alto (incluye empates).
\echo 28. Estudiante con promedio más alto (incluye empates).
SELECT nombre,apellido,promedio FROM estudiantes WHERE promedio=(SELECT MAX(promedio) FROM estudiantes) ORDER BY matricula;
-- 29. Asignaturas con créditos por encima del promedio.
\echo 29. Asignaturas con créditos por encima del promedio.
SELECT COUNT(*) AS asignaturas FROM asignaturas WHERE creditos_teoria+creditos_practica>(SELECT AVG(creditos_teoria+creditos_practica) FROM asignaturas);
-- 30. Mayor presupuesto (incluye empates).
\echo 30. Mayor presupuesto (incluye empates).
SELECT nombre,presupuesto FROM departamentos WHERE presupuesto=(SELECT MAX(presupuesto) FROM departamentos) ORDER BY id_departamento;
-- 31. Departamento con más profesores (incluye empates).
\echo 31. Departamento con más profesores (incluye empates).
WITH conteos AS (SELECT d.id_departamento,d.nombre,COUNT(p.dni) AS cantidad FROM departamentos d LEFT JOIN profesores p USING(id_departamento) GROUP BY d.id_departamento,d.nombre) SELECT nombre,cantidad FROM conteos WHERE cantidad=(SELECT MAX(cantidad) FROM conteos) ORDER BY nombre;
-- 32. Profesor que imparte más grupos (incluye empates).
\echo 32. Profesor que imparte más grupos (incluye empates).
WITH conteos AS (SELECT p.dni,CONCAT(p.nombre,' ',p.apellido) AS profesor,COUNT(*) AS grupos FROM profesores p JOIN grupos g ON g.dni_profesor=p.dni WHERE g.semestre='2024-1' GROUP BY p.dni,p.nombre,p.apellido) SELECT profesor,grupos FROM conteos WHERE grupos=(SELECT MAX(grupos) FROM conteos) ORDER BY profesor;
-- 33. Tutores con más de dos estudiantes.
\echo 33. Tutores con más de dos estudiantes.
SELECT p.dni,p.nombre,p.apellido,COUNT(*) AS estudiantes FROM estudiantes e JOIN profesores p ON p.dni=e.tutor_dni GROUP BY p.dni,p.nombre,p.apellido HAVING COUNT(*)>2 ORDER BY p.dni;
-- 34. Promedio de calificaciones finales aprobadas.
\echo 34. Promedio de calificaciones finales aprobadas.
SELECT AVG(calificacion_final) AS promedio_aprobados FROM inscripciones WHERE estado='Aprobado';
-- 35. Asignaturas por nivel.
\echo 35. Asignaturas por nivel.
SELECT nivel,COUNT(*) AS asignaturas FROM asignaturas GROUP BY nivel ORDER BY nivel;
-- 36. Grupos al límite o sobrecupo (cifra oficial almacenada, NO COUNT de inscripciones).
\echo 36. Grupos al límite o sobrecupo (cifra oficial almacenada, NO COUNT de inscripciones).
SELECT COUNT(*) AS grupos_al_limite FROM grupos WHERE inscritos>=cupo;
-- 37. Asignaturas sin prerrequisitos.
\echo 37. Asignaturas sin prerrequisitos.
SELECT COUNT(*) AS asignaturas FROM asignaturas a WHERE NOT EXISTS(SELECT 1 FROM prerequisitos p WHERE p.asignatura=a.codigo);
-- 38. Profesores que no imparten grupos en 2024-1.
\echo 38. Profesores que no imparten grupos en 2024-1.
SELECT COUNT(*) AS profesores FROM profesores p WHERE NOT EXISTS(SELECT 1 FROM grupos g WHERE g.dni_profesor=p.dni AND g.semestre='2024-1');
-- 39. Estudiantes con promedio superior al promedio general.
\echo 39. Estudiantes con promedio superior al promedio general.
SELECT COUNT(*) AS estudiantes FROM estudiantes WHERE promedio>(SELECT AVG(promedio) FROM estudiantes);
-- 40. Asignatura con más inscripciones registradas (incluye empates).
\echo 40. Asignatura con más inscripciones registradas (incluye empates).
WITH conteos AS (SELECT a.codigo,a.nombre,COUNT(*) AS inscripciones FROM inscripciones i JOIN grupos g USING(id_grupo) JOIN asignaturas a ON a.codigo=g.codigo_asignatura WHERE g.semestre='2024-1' GROUP BY a.codigo,a.nombre) SELECT codigo,nombre,inscripciones FROM conteos WHERE inscripciones=(SELECT MAX(inscripciones) FROM conteos) ORDER BY codigo;
