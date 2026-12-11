-- DATOS SINTETICOS RECONSTRUIDOS a partir de respuestas esperadas del cuestionario.
-- No son los archivos revisados 2027-1. No presentar como datos originales.
BEGIN;
DO $$ BEGIN
 IF current_database()<>'universidad_avanzada' THEN RAISE EXCEPTION 'Seleccione universidad_avanzada'; END IF;
 IF EXISTS(SELECT 1 FROM departamentos) THEN RAISE EXCEPTION 'La carga ya existe'; END IF;
END $$;

INSERT INTO departamentos(id_departamento,nombre,presupuesto) VALUES
(1,'Ciencias de la Computación',450000),
(2,'Matemáticas',380000),
(3,'Ingeniería de Software',420000),
(4,'Sistemas de Información',400000),
(5,'Redes',410000),
(6,'Seguridad Informática',500000),
(7,'Inteligencia Artificial',600000);

INSERT INTO profesores(dni,nombre,apellido,categoria,id_departamento,fecha_ingreso,salario) VALUES
('P001','Ana','García Martínez','TIT',1,'2018-08-01',55000),
('P002','Luis','Pérez Luna','AUX',1,'2018-08-01',42000),
('P003','Elena','Ruiz Soto','TIT',2,'2018-08-01',54000),
('P004','Mario','López Díaz','AUX',2,'2018-08-01',42000),
('P005','Jorge','Ramos Cruz','TIT',3,'2018-08-01',52000),
('P006','Lucía','Vega Mora','AUX',3,'2018-08-01',42000),
('P007','Patricia','Hernández Cruz','TIT',4,'2018-08-01',60000),
('P008','Roberto','Silva Moreno','AUX',1,'2018-08-01',38000),
('P009','Eva','Torres León','AUX',4,'2018-08-01',42000),
('P010','Diego','Ortiz Ríos','TIT',5,'2018-08-01',50000),
('P011','Laura','Núñez Gil','AUX',5,'2018-08-01',42000),
('P012','Pablo','Santos Rey','TIT',6,'2018-08-01',49000),
('P013','Sofía','Castro Sol','AUX',6,'2018-08-01',42000),
('P014','Marco','Flores Paz','AUX',7,'2018-08-01',42000),
('P015','Irene','Méndez Mar','AUX',7,'2018-08-01',42000);

INSERT INTO estudiantes(matricula,nombre,apellido,promedio,tutor_dni) VALUES
('2023-001','Carmen','Flores Vega',9.5,'P001'),
('2023-002','Estudiante 2','Prueba',9.3,'P001'),
('2021-003','Estudiante 3','Prueba',9.2,'P001'),
('2023-004','Estudiante 4','Prueba',9.1,'P003'),
('2023-005','Estudiante 5','Prueba',9,'P003'),
('2023-006','Estudiante 6','Prueba',8.9,'P005'),
('2023-007','Estudiante 7','Prueba',8.9,'P005'),
('2023-008','Estudiante 8','Prueba',8.8,'P007'),
('2022-001','Estudiante 9','Prueba',8.5,'P007'),
('2022-002','Estudiante 10','Prueba',8.4,'P010'),
('2022-003','Estudiante 11','Prueba',8.3,'P010'),
('2022-004','Estudiante 12','Prueba',8.2,'P012'),
('2022-005','Estudiante 13','Prueba',8.1,'P012'),
('2021-001','Estudiante 14','Prueba',8.1,'P014'),
('2021-002','Estudiante 15','Prueba',8.0,'P014');

INSERT INTO asignaturas(codigo,nombre,id_departamento,creditos_teoria,creditos_practica,nivel) VALUES
('CS101','Programación I',1,4,2,'Básico'),
('CS102','Estructuras de Datos',1,4,2,'Básico'),
('CS201','Bases de Datos',1,4,2,'Básico'),
('CS202','Algoritmos',1,4,3,'Básico'),
('CS301','Sistemas Operativos',4,4,2,'Intermedio'),
('CS302','Computación Distribuida',4,4,3,'Intermedio'),
('MA101','Cálculo I',2,4,2,'Intermedio'),
('MA201','Cálculo II',2,4,2,'Intermedio'),
('MA301','Álgebra Lineal',2,4,2,'Intermedio'),
('SE201','Ingeniería de Software I',3,4,2,'Intermedio'),
('SE202','Ingeniería de Software II',3,4,3,'Intermedio'),
('SE301','Arquitectura de Software',3,4,2,'Intermedio'),
('SI201','Sistemas de Información',4,4,2,'Avanzado'),
('SI301','Gestión de Información',4,4,2,'Avanzado'),
('NET201','Redes I',5,4,3,'Avanzado'),
('NET301','Redes II',5,4,2,'Avanzado'),
('SEC201','Fundamentos de Seguridad',6,4,2,'Avanzado'),
('SEC301','Seguridad de Redes',6,4,3,'Avanzado'),
('SEC401','Seguridad Avanzada',6,4,3,'Avanzado'),
('AI201','Inteligencia Artificial I',7,4,2,'Especialización'),
('AI301','Aprendizaje Automático',7,4,2,'Especialización');

INSERT INTO grupos(id_grupo,codigo_grupo,codigo_asignatura,dni_profesor,semestre,cupo,inscritos) VALUES
(1,'CS101-A','CS101','P001','2024-1',40,32),
(2,'CS101-B','CS101','P001','2024-1',40,40),
(3,'CS102-A','CS102','P001','2024-1',40,30),
(4,'CS201-A','CS201','P001','2024-1',40,32),
(5,'CS202-A','CS202','P002','2024-1',40,30),
(6,'MA101-A','MA101','P003','2024-1',45,40),
(7,'CS301-A','CS301','P007','2024-1',40,30),
(8,'CS302-A','CS302','P005','2024-1',40,28),
(9,'MA101-B','MA101','P003','2024-1',45,46),
(10,'MA201-A','MA201','P003','2024-1',40,30),
(11,'SE201-A','SE201','P004','2024-1',40,28),
(12,'SE202-A','SE202','P006','2024-1',40,28),
(13,'SI201-A','SI201','P009','2024-1',40,25),
(14,'NET201-A','NET201','P010','2024-1',40,28),
(15,'SEC201-A','SEC201','P011','2024-1',40,24),
(16,'SEC301-A','SEC301','P012','2024-1',40,25),
(17,'SEC401-A','SEC401','P013','2024-1',40,22),
(18,'AI201-A','AI201','P014','2024-1',40,25),
(19,'AI301-A','AI301','P015','2024-1',40,25);

INSERT INTO prerequisitos(asignatura,prerequisito,obligatorio) VALUES
('CS102','CS101',TRUE),
('CS201','CS102',TRUE),
('CS202','CS102',TRUE),
('CS301','CS201',TRUE),
('CS302','CS301',TRUE),
('MA201','MA101',TRUE),
('MA301','MA201',FALSE),
('SE202','SE201',TRUE),
('SE301','SE202',TRUE),
('SI301','SI201',TRUE),
('NET301','NET201',TRUE),
('SEC301','SEC201',TRUE),
('SEC401','SEC301',TRUE),
('AI201','MA301',TRUE),
('AI301','AI201',TRUE),
('CS302','CS202',TRUE),
('SE301','CS201',TRUE),
('SEC401','NET301',TRUE),
('AI301','CS202',TRUE);

INSERT INTO inscripciones(matricula_estudiante,id_grupo,estado,calificacion_final) VALUES
('2023-001',1,'Aprobado',8.5),
('2023-002',2,'Aprobado',9.2),
('2023-001',3,'Aprobado',9.1),
('2021-003',3,'Aprobado',8.4),
('2023-004',3,'Aprobado',9.0),
('2023-005',4,'Aprobado',8.7),
('2023-006',4,'Aprobado',9.3),
('2023-007',5,'Aprobado',8.8),
('2023-002',5,'Aprobado',8.9),
('2022-001',7,'Aprobado',9.4),
('2022-001',8,'Aprobado',8.6),
('2022-001',17,'Aprobado',9.0),
('2022-005',10,'Aprobado',8.8),
('2022-005',11,'Aprobado',8.68),
('2022-002',6,'Inscrito',NULL),
('2022-003',9,'Inscrito',NULL),
('2022-004',15,'Inscrito',NULL);

INSERT INTO evaluaciones_docentes(matricula_estudiante,id_grupo,calificacion) VALUES
('2022-001',7,9),
('2023-001',1,9);

INSERT INTO proyectos_investigacion(id_proyecto,nombre,id_departamento,dni_investigador_principal) VALUES
(1,'Proyecto de computación',1,'P001'),
(2,'Proyecto de redes',5,'P010'),
(3,'Proyecto de matemáticas',2,'P003');

INSERT INTO colaboradores_proyecto(id_proyecto,dni_colaborador) VALUES
(1,'P002'),
(2,'P001'),
(3,'P004');

INSERT INTO publicaciones(id_publicacion,titulo,id_proyecto) VALUES
(1,'Publicación de prueba 1',1),
(2,'Publicación de prueba 2',2),
(3,'Publicación de prueba 3',3),
(10,'Publicación de prueba 10',3);

INSERT INTO autores_publicacion(id_publicacion,dni_autor) VALUES
(1,'P001'),
(1,'P002'),
(1,'P003'),
(2,'P001'),
(3,'P004'),
(10,'P003');

INSERT INTO tutorias(matricula_estudiante,dni_profesor,asignatura,fecha) VALUES
('2023-001','P001','CS101','2024-02-01'),
('2023-002','P001','CS102','2024-02-02'),
('2021-003','P001','CS201','2024-02-03'),
('2022-001','P007','CS301','2024-02-04');

INSERT INTO historial_cambios_academicos(tipo_cambio,valor_anterior,valor_nuevo,fecha) VALUES
('Cambio_Codigo','CS100','CS101','2024-01-01');

SELECT setval(pg_get_serial_sequence('departamentos','id_departamento'),(SELECT max(id_departamento) FROM departamentos));

SELECT setval(pg_get_serial_sequence('grupos','id_grupo'),(SELECT max(id_grupo) FROM grupos));

SELECT setval(pg_get_serial_sequence('proyectos_investigacion','id_proyecto'),(SELECT max(id_proyecto) FROM proyectos_investigacion));

SELECT setval(pg_get_serial_sequence('publicaciones','id_publicacion'),(SELECT max(id_publicacion) FROM publicaciones));

COMMIT;
