
--LIMPIEZA 

DROP PUBLIC SYNONYM PRESTAMO_PUB;
DROP PUBLIC SYNONYM EJEMPLAR_PUB;
DROP PUBLIC SYNONYM LIBRO_PUB;
DROP PUBLIC SYNONYM EMPLEADO_PUB;
DROP USER PRY2205_USER1 CASCADE;
DROP USER PRY2205_USER2 CASCADE;
DROP ROLE PRY2205_ROL_D;
DROP ROLE PRY2205_ROL_P;

-- CASO 1: ESTRATEGIA DE SEGURIDAD 

CREATE USER PRY2205_USER1 IDENTIFIED BY Lanita12345678;
CREATE USER PRY2205_USER2 IDENTIFIED BY Lanita123456789;

GRANT UNLIMITED TABLESPACE TO PRY2205_USER1;
-- Crear roles
CREATE ROLE PRY2205_ROL_D;
CREATE ROLE PRY2205_ROL_P;

-- ROL_D (Dueño): Crear objetos, vistas, sinónimos, otorgar permisos 
GRANT CONNECT, RESOURCE, CREATE VIEW, CREATE SYNONYM TO PRY2205_ROL_D;
GRANT CREATE PUBLIC SYNONYM, DROP PUBLIC SYNONYM, GRANT ANY OBJECT PRIVILEGE TO PRY2205_ROL_D;

-- ROL_P (Procesos): Crear secuencias, disparadores, tablas 
GRANT CONNECT, CREATE SEQUENCE, CREATE TRIGGER, CREATE TABLE TO PRY2205_ROL_P;

-- Asignación de Roles a Usuarios
GRANT PRY2205_ROL_D TO PRY2205_USER1;
GRANT PRY2205_ROL_P TO PRY2205_USER2;



-- CASO 1: ESTRATEGIA DE SEGURIDAD (Creación de Sinónimos Públicos)

CREATE OR REPLACE PUBLIC SYNONYM PRESTAMO_PUB FOR PRY2205_USER1.PRESTAMO;
CREATE OR REPLACE PUBLIC SYNONYM EJEMPLAR_PUB FOR PRY2205_USER1.EJEMPLAR;
CREATE OR REPLACE PUBLIC SYNONYM LIBRO_PUB FOR PRY2205_USER1.LIBRO;
CREATE OR REPLACE PUBLIC SYNONYM EMPLEADO_PUB FOR PRY2205_USER1.EMPLEADO;


-- COMIENZO DEL SCRIPT DE ESQUEMA:
ALTER SESSION SET NLS_DATE_FORMAT='DD/MM/RRRR'; 

-- ELIMINACIÓN DE TABLAS 
DROP TABLE editorial CASCADE CONSTRAINTS;
DROP TABLE escuela CASCADE CONSTRAINTS;
DROP TABLE carrera CASCADE CONSTRAINTS;
DROP TABLE empleado CASCADE CONSTRAINTS;
DROP TABLE alumno CASCADE CONSTRAINTS;
DROP TABLE libro CASCADE CONSTRAINTS;
DROP TABLE autor CASCADE CONSTRAINTS;
DROP TABLE ejemplar CASCADE CONSTRAINTS;
DROP TABLE prestamo CASCADE CONSTRAINTS;
DROP TABLE VALOR_MULTA_PRESTAMO;
DROP TABLE DETALLE_PRESTAMO_MENSUAL;
DROP TABLE REBAJA_MULTA CASCADE CONSTRAINTS; 
DROP TABLE resumen_prestamo_mensual;
DROP TABLE ERROR_PROCESO_PRESTAMO CASCADE CONSTRAINTS;


-- CREACION DE TABLAS 
CREATE TABLE AUTOR(
  libroid       NUMBER (5) NOT NULL,
  autorid        NUMBER (3) NOT NULL,
  nombre         VARCHAR2 (40) NOT NULL,
  apellidos      VARCHAR2 (40));
ALTER TABLE AUTOR ADD CONSTRAINT AUTOR_PK PRIMARY KEY (libroid,autorid);

CREATE TABLE CARRERA(
  carreraid   NUMBER (3) NOT NULL,
  descripcion VARCHAR2 (50) NOT NULL,
  escuelaid   NUMBER (3) NOT NULL);
ALTER TABLE CARRERA ADD CONSTRAINT CARRERA_PK PRIMARY KEY (carreraid);

CREATE TABLE EDITORIAL(
  editorialid   NUMBER (3) NOT NULL,
  nombre         VARCHAR2 (60) NOT NULL);
ALTER TABLE EDITORIAL ADD CONSTRAINT EDITORIAL_PK PRIMARY KEY (editorialid);

CREATE TABLE ESCUELA(
  escuelaid   NUMBER (3) NOT NULL,
  descripcion VARCHAR2 (50) NOT NULL);
ALTER TABLE ESCUELA ADD CONSTRAINT ESCUELA_PK PRIMARY KEY (escuelaid);

CREATE TABLE EMPLEADO(
  empleadoid    NUMBER (3) NOT NULL,
  nombre         VARCHAR2 (30) NOT NULL,
  apaterno       VARCHAR2 (30) NOT NULL,
  amaterno       VARCHAR2 (30) NOT NULL,
  fono           NUMBER (9) NOT NULL,
  email          VARCHAR2 (60) NOT NULL);
ALTER TABLE EMPLEADO ADD CONSTRAINT EMPLEADO_PK PRIMARY KEY (empleadoid);

CREATE TABLE LIBRO(
  libroid        NUMBER (5) NOT NULL,
  isbn           VARCHAR2 (20) NOT NULL,
  nombre_libro   VARCHAR2 (70) NOT NULL,
  precio         NUMBER (7) NOT NULL,
  edicion        NUMBER (3),
  editorialid    NUMBER (3) NOT NULL);
ALTER TABLE LIBRO ADD CONSTRAINT LIBRO_PK PRIMARY KEY (libroid);

CREATE TABLE ALUMNO(
  alumnoid      NUMBER (7) NOT NULL,
  nombre         VARCHAR2 (30) NOT NULL,
  apaterno       VARCHAR2 (30) NOT NULL,
  amaterno       VARCHAR2 (30) NOT NULL,
  fono           NUMBER (9) NOT NULL,
  email          VARCHAR2 (60) NOT NULL,
  carreraid      NUMBER (3) NOT NULL);
ALTER TABLE ALUMNO ADD CONSTRAINT ALUMNO_PK PRIMARY KEY (alumnoid);

CREATE TABLE EJEMPLAR(
  libroid        NUMBER (5) NOT NULL,
  ejemplarid     NUMBER (4) NOT NULL,
  ubicacion      VARCHAR2 (60));
ALTER TABLE EJEMPLAR ADD CONSTRAINT EJEMPLAR_PK PRIMARY KEY (libroid,ejemplarid);

CREATE TABLE PRESTAMO(
  prestamoid     NUMBER (8) NOT NULL,
  fechainicio    DATE NOT NULL,
  fechatermino   DATE NOT NULL,
  fechaentrega   DATE,
  libroid        NUMBER (5) NOT NULL,
  ejemplarid     NUMBER (4) NOT NULL,
  alumnoid       NUMBER (7) NOT NULL,
  empleadoid     NUMBER (3) NOT NULL);
ALTER TABLE PRESTAMO ADD CONSTRAINT PRESTAMO_PK PRIMARY KEY (prestamoid);

CREATE TABLE REBAJA_MULTA(
  carreraid   NUMBER (3) NOT NULL,
  porc_rebaja_multa   NUMBER (3) NOT NULL);
ALTER TABLE REBAJA_MULTA ADD CONSTRAINT REBAJA_MULTA_PK PRIMARY KEY (carreraid);

-- CLAVES FORANEAS 
ALTER TABLE ALUMNO ADD CONSTRAINT ALUMNO_CARRERA_FK
  FOREIGN KEY (carreraid)
  REFERENCES CARRERA (carreraid);

ALTER TABLE CARRERA ADD CONSTRAINT CARRERA_ESCUELA_FK
  FOREIGN KEY (escuelaid)
  REFERENCES ESCUELA (escuelaid);

ALTER TABLE AUTOR ADD CONSTRAINT AUTOR_LIBRO_FK
  FOREIGN KEY (libroid)
  REFERENCES LIBRO (libroid);

ALTER TABLE LIBRO ADD CONSTRAINT LIBRO_EDITORIAL_FK
  FOREIGN KEY (editorialid)
  REFERENCES EDITORIAL (editorialid);

ALTER TABLE EJEMPLAR ADD CONSTRAINT EJEMPLAR_LIBRO_FK
  FOREIGN KEY (libroid)
  REFERENCES LIBRO (libroid);

ALTER TABLE PRESTAMO ADD CONSTRAINT PRESTAMO_EJEMPLAR_FK
  FOREIGN KEY (libroid,ejemplarid)
  REFERENCES EJEMPLAR (libroid,ejemplarid);

ALTER TABLE PRESTAMO ADD CONSTRAINT PRESTAMO_ALUMNO_FK
  FOREIGN KEY (alumnoid)
  REFERENCES ALUMNO (alumnoid);

ALTER TABLE PRESTAMO ADD CONSTRAINT PRESTAMO_EMPLEADO_FK
  FOREIGN KEY (empleadoid)
  REFERENCES EMPLEADO (empleadoid);
  
ALTER TABLE REBAJA_MULTA ADD CONSTRAINT REBAJA_MULTA_CARRERA_FK
  FOREIGN KEY (carreraid)
  REFERENCES CARRERA (carreraid);

-- CARGA DE DATOS SCRIPT ESQUEMA POBLADO
INSERT INTO ESCUELA (escuelaid, descripcion) VALUES (1,'Escuela de Administracion y Negocios');
INSERT INTO ESCUELA (escuelaid, descripcion) VALUES (2,'Escuela de Informatica y Telecomunicaciones');
INSERT INTO ESCUELA (escuelaid, descripcion) VALUES (3,'Escuela de Ingenieria');
INSERT INTO ESCUELA (escuelaid, descripcion) VALUES (4,'Escuela de Salud');
INSERT INTO ESCUELA (escuelaid, descripcion) VALUES (5,'Escuela de Construccion');
INSERT INTO ESCUELA (escuelaid, descripcion) VALUES (6,'Escuela de Diseño');
INSERT INTO ESCUELA (escuelaid, descripcion) VALUES (7,'Escuela de Comunicaciones');
INSERT INTO ESCUELA (escuelaid, descripcion) VALUES (8,'Escuela de Turismo');

INSERT INTO CARRERA (carreraid, descripcion, escuelaid) VALUES (101,'Ingenieria en Administracion',1);
INSERT INTO CARRERA (carreraid, descripcion, escuelaid) VALUES (102,'Contador Auditor',1);
INSERT INTO CARRERA (carreraid, descripcion, escuelaid) VALUES (103,'Tecnico en Administracion',1);
INSERT INTO CARRERA (carreraid, descripcion, escuelaid) VALUES (201,'Ingenieria en Informatica',2);
INSERT INTO CARRERA (carreraid, descripcion, escuelaid) VALUES (202,'Tecnico en Informatica',2);
INSERT INTO CARRERA (carreraid, descripcion, escuelaid) VALUES (301,'Ingenieria Electrica',3);
INSERT INTO CARRERA (carreraid, descripcion, escuelaid) VALUES (302,'Tecnico en Electricidad',3);

INSERT INTO EMPLEADO (empleadoid, nombre, apaterno, amaterno, fono, email) VALUES (100,'Juan','Tapia','Pizarro',987654321,'juan.tapia@duoc.cl');
INSERT INTO EMPLEADO (empleadoid, nombre, apaterno, amaterno, fono, email) VALUES (110,'Maria','Vargas','Varela',912345678,'maria.vargas@duoc.cl');
INSERT INTO EMPLEADO (empleadoid, nombre, apaterno, amaterno, fono, email) VALUES (120,'Jorge','Perez','Perez',987456123,'jorge.perez@duoc.cl');
INSERT INTO EMPLEADO (empleadoid, nombre, apaterno, amaterno, fono, email) VALUES (130,'Ana','Contreras','Orellana',914785236,'ana.contreras@duoc.cl');
INSERT INTO EMPLEADO (empleadoid, nombre, apaterno, amaterno, fono, email) VALUES (140,'Luis','Morales','Muñoz',936985214,'luis.morales@duoc.cl');
INSERT INTO EMPLEADO (empleadoid, nombre, apaterno, amaterno, fono, email) VALUES (150,'Sofía','García','Rojas',925874136,'sofia.garcia@duoc.cl');
INSERT INTO EMPLEADO (empleadoid, nombre, apaterno, amaterno, fono, email) VALUES (160,'Pedro','Silva','Guzmán',978945612,'pedro.silva@duoc.cl');
INSERT INTO EMPLEADO (empleadoid, nombre, apaterno, amaterno, fono, email) VALUES (170,'Elena','Rodríguez','Soto',965412378,'elena.rodriguez@duoc.cl');
INSERT INTO EMPLEADO (empleadoid, nombre, apaterno, amaterno, fono, email) VALUES (180,'Andrés','López','Núñez',941785236,'andres.lopez@duoc.cl');
INSERT INTO EMPLEADO (empleadoid, nombre, apaterno, amaterno, fono, email) VALUES (190,'Paz','Hernández','Díaz',958741236,'paz.hernandez@duoc.cl');

INSERT INTO ALUMNO (alumnoid, nombre, apaterno, amaterno, fono, email, carreraid) VALUES (1111111,'Carlos','Jofre','Perez',988888888,'carlos.jofre@duoc.cl',101);
INSERT INTO ALUMNO (alumnoid, nombre, apaterno, amaterno, fono, email, carreraid) VALUES (2222222,'Daniela','Soto','Rojas',977777777,'daniela.soto@duoc.cl',102);
INSERT INTO ALUMNO (alumnoid, nombre, apaterno, amaterno, fono, email, carreraid) VALUES (3333333,'Felipe','Araya','Bravo',966666666,'felipe.araya@duoc.cl',103);
INSERT INTO ALUMNO (alumnoid, nombre, apaterno, amaterno, fono, email, carreraid) VALUES (4444444,'Gabriela','Muñoz','Lagos',955555555,'gabriela.muñoz@duoc.cl',201);
INSERT INTO ALUMNO (alumnoid, nombre, apaterno, amaterno, fono, email, carreraid) VALUES (5555555,'Héctor','Riquelme','Castro',944444444,'hector.riquelme@duoc.cl',202);
INSERT INTO ALUMNO (alumnoid, nombre, apaterno, amaterno, fono, email, carreraid) VALUES (6666666,'Isidora','Vidal','Gálvez',933333333,'isidora.vidal@duoc.cl',301);
INSERT INTO ALUMNO (alumnoid, nombre, apaterno, amaterno, fono, email, carreraid) VALUES (7777777,'Javier','Salas','Flores',922222222,'javier.salas@duoc.cl',302);
INSERT INTO ALUMNO (alumnoid, nombre, apaterno, amaterno, fono, email, carreraid) VALUES (8888888,'Karina','Ojeda','Díaz',911111111,'karina.ojeda@duoc.cl',101);
INSERT INTO ALUMNO (alumnoid, nombre, apaterno, amaterno, fono, email, carreraid) VALUES (9999999,'Laura','Henríquez','Soto',900000000,'laura.henriquez@duoc.cl',201);
INSERT INTO ALUMNO (alumnoid, nombre, apaterno, amaterno, fono, email, carreraid) VALUES (1010101,'Miguel','Navarro','Vera',999999999,'miguel.navarro@duoc.cl',102);
INSERT INTO ALUMNO (alumnoid, nombre, apaterno, amaterno, fono, email, carreraid) VALUES (1212121,'Nicole','Bustos','Leal',988887777,'nicole.bustos@duoc.cl',103);
INSERT INTO ALUMNO (alumnoid, nombre, apaterno, amaterno, fono, email, carreraid) VALUES (1313131,'Oscar','Cortés','Pinto',977776666,'oscar.cortes@duoc.cl',202);
INSERT INTO ALUMNO (alumnoid, nombre, apaterno, amaterno, fono, email, carreraid) VALUES (1414141,'Paula','Figueroa','Castro',966665555,'paula.figueroa@duoc.cl',301);
INSERT INTO ALUMNO (alumnoid, nombre, apaterno, amaterno, fono, email, carreraid) VALUES (1515151,'Quentin','Garrido','Rojas',955554444,'quentin.garrido@duoc.cl',302);
INSERT INTO ALUMNO (alumnoid, nombre, apaterno, amaterno, fono, email, carreraid) VALUES (1616161,'Rocío','Herrera','Silva',944443333,'rocio.herrera@duoc.cl',101);
INSERT INTO ALUMNO (alumnoid, nombre, apaterno, amaterno, fono, email, carreraid) VALUES (1717171,'Sergio','Inostroza','Vega',933332222,'sergio.inostroza@duoc.cl',201);

INSERT INTO EDITORIAL (editorialid, nombre) VALUES (1,'Santillana');
INSERT INTO EDITORIAL (editorialid, nombre) VALUES (2,'McGraw-Hill');
INSERT INTO EDITORIAL (editorialid, nombre) VALUES (3,'Pearson');
INSERT INTO EDITORIAL (editorialid, nombre) VALUES (4,'Ariel');

INSERT INTO LIBRO (libroid, isbn, nombre_libro, precio, edicion, editorialid) VALUES (10001,'978-956-1111-1','Fundamentos de Programación',35000,5,2);
INSERT INTO LIBRO (libroid, isbn, nombre_libro, precio, edicion, editorialid) VALUES (10002,'978-956-2222-2','Bases de Datos Relacionales',40000,3,2);
INSERT INTO LIBRO (libroid, isbn, nombre_libro, precio, edicion, editorialid) VALUES (10003,'978-956-3333-3','Contabilidad para Dummies',28000,1,1);
INSERT INTO LIBRO (libroid, isbn, nombre_libro, precio, edicion, editorialid) VALUES (10004,'978-956-4444-4','Circuitos Eléctricos Básicos',32000,2,3);
INSERT INTO LIBRO (libroid, isbn, nombre_libro, precio, edicion, editorialid) VALUES (10005,'978-956-5555-5','Gestión de Proyectos',45000,4,4);
INSERT INTO LIBRO (libroid, isbn, nombre_libro, precio, edicion, editorialid) VALUES (10006,'978-956-6666-6','Teoría de la Administración',38000,3,1);
INSERT INTO LIBRO (libroid, isbn, nombre_libro, precio, edicion, editorialid) VALUES (10007,'978-956-7777-7','Redes y Telecomunicaciones',42000,6,2);
INSERT INTO LIBRO (libroid, isbn, nombre_libro, precio, edicion, editorialid) VALUES (10008,'978-956-8888-8','Microeconomía Avanzada',31000,2,3);

INSERT INTO AUTOR (libroid, autorid, nombre, apellidos) VALUES (10001,1,'Laura','Gomez');
INSERT INTO AUTOR (libroid, autorid, nombre, apellidos) VALUES (10002,1,'Ricardo','Soto');
INSERT INTO AUTOR (libroid, autorid, nombre, apellidos) VALUES (10003,1,'Fernanda','Vargas');
INSERT INTO AUTOR (libroid, autorid, nombre, apellidos) VALUES (10004,1,'Alejandro','Reyes');
INSERT INTO AUTOR (libroid, autorid, nombre, apellidos) VALUES (10005,1,'Martina','Lopez');
INSERT INTO AUTOR (libroid, autorid, nombre, apellidos) VALUES (10006,1,'Javier','Contreras');
INSERT INTO AUTOR (libroid, autorid, nombre, apellidos) VALUES (10007,1,'Claudia','Morales');
INSERT INTO AUTOR (libroid, autorid, nombre, apellidos) VALUES (10008,1,'Patricio','Pizarro');

INSERT INTO EJEMPLAR (libroid, ejemplarid, ubicacion) VALUES (10001,1,'Pasillo A, Estante 1');
INSERT INTO EJEMPLAR (libroid, ejemplarid, ubicacion) VALUES (10001,2,'Pasillo A, Estante 1');
INSERT INTO EJEMPLAR (libroid, ejemplarid, ubicacion) VALUES (10001,3,'Pasillo A, Estante 1');
INSERT INTO EJEMPLAR (libroid, ejemplarid, ubicacion) VALUES (10002,1,'Pasillo B, Estante 2');
INSERT INTO EJEMPLAR (libroid, ejemplarid, ubicacion) VALUES (10002,2,'Pasillo B, Estante 2');
INSERT INTO EJEMPLAR (libroid, ejemplarid, ubicacion) VALUES (10003,1,'Pasillo C, Estante 3');
INSERT INTO EJEMPLAR (libroid, ejemplarid, ubicacion) VALUES (10003,2,'Pasillo C, Estante 3');
INSERT INTO EJEMPLAR (libroid, ejemplarid, ubicacion) VALUES (10004,1,'Pasillo D, Estante 4');
INSERT INTO EJEMPLAR (libroid, ejemplarid, ubicacion) VALUES (10004,2,'Pasillo D, Estante 4');
INSERT INTO EJEMPLAR (libroid, ejemplarid, ubicacion) VALUES (10004,3,'Pasillo D, Estante 4');
INSERT INTO EJEMPLAR (libroid, ejemplarid, ubicacion) VALUES (10004,4,'Pasillo D, Estante 4');
INSERT INTO EJEMPLAR (libroid, ejemplarid, ubicacion) VALUES (10005,1,'Pasillo E, Estante 5');
INSERT INTO EJEMPLAR (libroid, ejemplarid, ubicacion) VALUES (10006,1,'Pasillo F, Estante 6');
INSERT INTO EJEMPLAR (libroid, ejemplarid, ubicacion) VALUES (10006,2,'Pasillo F, Estante 6');
INSERT INTO EJEMPLAR (libroid, ejemplarid, ubicacion) VALUES (10006,3,'Pasillo F, Estante 6');
INSERT INTO EJEMPLAR (libroid, ejemplarid, ubicacion) VALUES (10007,1,'Pasillo G, Estante 7');
INSERT INTO EJEMPLAR (libroid, ejemplarid, ubicacion) VALUES (10007,2,'Pasillo G, Estante 7');
INSERT INTO EJEMPLAR (libroid, ejemplarid, ubicacion) VALUES (10008,1,'Pasillo H, Estante 8');
INSERT INTO EJEMPLAR (libroid, ejemplarid, ubicacion) VALUES (10008,2,'Pasillo H, Estante 8');
INSERT INTO EJEMPLAR (libroid, ejemplarid, ubicacion) VALUES (10008,3,'Pasillo H, Estante 8');

INSERT INTO PRESTAMO (prestamoid, fechainicio, fechatermino, fechaentrega, libroid, ejemplarid, alumnoid, empleadoid) VALUES (1,'01/03/2023','15/03/2023','15/03/2023',10001,1,1111111,100);
INSERT INTO PRESTAMO (prestamoid, fechainicio, fechatermino, fechaentrega, libroid, ejemplarid, alumnoid, empleadoid) VALUES (2,'01/03/2023','15/03/2023','16/03/2023',10002,1,2222222,110); -- Atraso: 1 día
INSERT INTO PRESTAMO (prestamoid, fechainicio, fechatermino, fechaentrega, libroid, ejemplarid, alumnoid, empleadoid) VALUES (3,'01/03/2023','15/03/2023','20/03/2023',10003,1,3333333,120); -- Atraso: 5 días
INSERT INTO PRESTAMO (prestamoid, fechainicio, fechatermino, fechaentrega, libroid, ejemplarid, alumnoid, empleadoid) VALUES (4,'05/03/2023','20/03/2023',NULL,10004,1,4444444,130); -- Pendiente
INSERT INTO PRESTAMO (prestamoid, fechainicio, fechatermino, fechaentrega, libroid, ejemplarid, alumnoid, empleadoid) VALUES (5,'05/03/2023','20/03/2023','25/03/2023',10005,1,5555555,140); -- Atraso: 5 días
INSERT INTO PRESTAMO (prestamoid, fechainicio, fechatermino, fechaentrega, libroid, ejemplarid, alumnoid, empleadoid) VALUES (6,'05/03/2023','20/03/2023','22/03/2023',10006,1,6666666,150); -- Atraso: 2 días (Empleado 150)
INSERT INTO PRESTAMO (prestamoid, fechainicio, fechatermino, fechaentrega, libroid, ejemplarid, alumnoid, empleadoid) VALUES (7,'10/03/2023','25/03/2023','25/03/2023',10007,1,7777777,160);
INSERT INTO PRESTAMO (prestamoid, fechainicio, fechatermino, fechaentrega, libroid, ejemplarid, alumnoid, empleadoid) VALUES (8,'10/03/2023','25/03/2023','28/03/2023',10008,1,8888888,170); -- Atraso: 3 días
INSERT INTO PRESTAMO (prestamoid, fechainicio, fechatermino, fechaentrega, libroid, ejemplarid, alumnoid, empleadoid) VALUES (9,'10/03/2023','25/03/2023','01/04/2023',10001,2,9999999,180); -- Atraso: 7 días (Empleado 180)
INSERT INTO PRESTAMO (prestamoid, fechainicio, fechatermino, fechaentrega, libroid, ejemplarid, alumnoid, empleadoid) VALUES (10,'15/03/2023','30/03/2023','30/03/2023',10002,2,1010101,190); -- (Empleado 190)
INSERT INTO PRESTAMO (prestamoid, fechainicio, fechatermino, fechaentrega, libroid, ejemplarid, alumnoid, empleadoid) VALUES (11,'15/03/2023','30/03/2023','05/04/2023',10003,2,1212121,100); -- Atraso: 6 días
INSERT INTO PRESTAMO (prestamoid, fechainicio, fechatermino, fechaentrega, libroid, ejemplarid, alumnoid, empleadoid) VALUES (12,'15/03/2023','30/03/2023',NULL,10004,2,1313131,110); -- Pendiente
INSERT INTO PRESTAMO (prestamoid, fechainicio, fechatermino, fechaentrega, libroid, ejemplarid, alumnoid, empleadoid) VALUES (13,'20/03/2023','04/04/2023','10/04/2023',10005,1,1414141,120); -- Atraso: 6 días
INSERT INTO PRESTAMO (prestamoid, fechainicio, fechatermino, fechaentrega, libroid, ejemplarid, alumnoid, empleadoid) VALUES (14,'20/03/2023','04/04/2023','04/04/2023',10006,2,1515151,130);
INSERT INTO PRESTAMO (prestamoid, fechainicio, fechatermino, fechaentrega, libroid, ejemplarid, alumnoid, empleadoid) VALUES (15,'20/03/2023','04/04/2023','06/04/2023',10007,2,1616161,140); -- Atraso: 2 días
INSERT INTO PRESTAMO (prestamoid, fechainicio, fechatermino, fechaentrega, libroid, ejemplarid, alumnoid, empleadoid) VALUES (16,'25/03/2023','09/04/2023','15/04/2023',10008,2,1717171,150); -- Atraso: 6 días (Empleado 150)
INSERT INTO PRESTAMO (prestamoid, fechainicio, fechatermino, fechaentrega, libroid, ejemplarid, alumnoid, empleadoid) VALUES (17,'25/03/2023','09/04/2023','12/04/2023',10001,3,1111111,160); -- Atraso: 3 días
INSERT INTO PRESTAMO (prestamoid, fechainicio, fechatermino, fechaentrega, libroid, ejemplarid, alumnoid, empleadoid) VALUES (18,'25/03/2023','09/04/2023','10/04/2023',10002,2,2222222,170); -- Atraso: 1 día
INSERT INTO PRESTAMO (prestamoid, fechainicio, fechatermino, fechaentrega, libroid, ejemplarid, alumnoid, empleadoid) VALUES (19,'30/03/2023','14/04/2023','14/04/2023',10003,1,3333333,180); -- (Empleado 180)
INSERT INTO PRESTAMO (prestamoid, fechainicio, fechatermino, fechaentrega, libroid, ejemplarid, alumnoid, empleadoid) VALUES (20,'30/03/2023','14/04/2023','16/04/2023',10004,3,4444444,190); -- Atraso: 2 días (Empleado 190)

INSERT INTO REBAJA_MULTA (carreraid, porc_rebaja_multa) VALUES (101,10);
INSERT INTO REBAJA_MULTA (carreraid, porc_rebaja_multa) VALUES (201,15);
INSERT INTO REBAJA_MULTA (carreraid, porc_rebaja_multa) VALUES (301,5);


--  OBTENCION DE ESTADISTICAS 
EXEC DBMS_STATS.GATHER_SCHEMA_STATS (ownname => 'PRY2205_USER1',degree => 8,cascade => TRUE,options => 'GATHER AUTO',estimate_percent => DBMS_STATS.AUTO_SAMPLE_SIZE,block_sample => FALSE,method_opt => 'FOR ALL COLUMNS SIZE AUTO',granularity => 'ALL',no_invalidate => FALSE,force => FALSE);
COMMIT;


--SEGURIDAD INTERNA Y PERMISOS A USER2

-- 1. CREACIÓN DE SINÓNIMOS PRIVADOS
CREATE OR REPLACE SYNONYM ALUMNO FOR PRY2205_USER1.ALUMNO;
CREATE OR REPLACE SYNONYM CARRERA FOR PRY2205_USER1.CARRERA;
CREATE OR REPLACE SYNONYM EMPLEADO FOR PRY2205_USER1.EMPLEADO;
CREATE OR REPLACE SYNONYM LIBRO FOR PRY2205_USER1.LIBRO;
CREATE OR REPLACE SYNONYM PRESTAMO FOR PRY2205_USER1.PRESTAMO;
CREATE OR REPLACE SYNONYM EJEMPLAR FOR PRY2205_USER1.EJEMPLAR;
CREATE OR REPLACE SYNONYM REBAJA_MULTA FOR PRY2205_USER1.REBAJA_MULTA;

-- 2. OTORGAR PRIVILEGIOS DE OBJETO A PRY2205_USER2 

GRANT SELECT ON PRESTAMO TO PRY2205_USER2;
GRANT SELECT ON EJEMPLAR TO PRY2205_USER2;
GRANT SELECT ON LIBRO TO PRY2205_USER2;
GRANT SELECT ON EMPLEADO TO PRY2205_USER2;


--  CASO 3.1 - CREACIÓN DE VISTA 

CREATE OR REPLACE VIEW VW_DETALLE_MULTAS AS
SELECT
    P.PRESTAMOID AS ID_PRESTAMO,
    A.NOMBRE || ' ' || A.APATERNO AS NOMBRE_ALUMNO,
    C.DESCRIPCION AS NOMBRE_CARRERA,
    L.LIBROID AS ID_LIBRO,

    TO_CHAR(L.PRECIO, 'FM999G999D99') AS VALOR_LIBRO,
    P.FECHA_TERMINO AS FECHA_TERMINO,
    P.FECHA_ENTREGA AS FECHA_ENTREGA,
    -- Días de atraso (FECHA_ENTREGA - FECHA_TERMINO)
    ROUND(P.FECHA_ENTREGA - P.FECHA_TERMINO) AS DIAS_ATRASO,
    -- Multa = 3% del valor del libro por día de atraso
    TO_CHAR(ROUND(0.03 * L.PRECIO * (P.FECHA_ENTREGA - P.FECHA_TERMINO)), 'FM999G999D99') AS VALOR_MULTA,

    NVL(RM.PORC_REBAJA_MULTA, 0) / 100 AS PORCENTAJE_REBAJA_MULTA,
    -- Valor Neto a Pagar (Multa * (1 - Porcentaje Rebaja))
    TO_CHAR(
        ROUND(
            (0.03 * L.PRECIO * (P.FECHA_ENTREGA - P.FECHA_TERMINO)) * (1 - NVL(RM.PORC_REBAJA_MULTA, 0) / 100)
        ), 'FM999G999D99') AS VALOR_REBAJADO
FROM
    PRESTAMO P
INNER JOIN ALUMNO A ON P.ALUMNOID = A.ALUMNOID
INNER JOIN CARRERA C ON A.CARRERAID = C.CARRERAID
INNER JOIN EJEMPLAR E ON P.EJEMPLARID = E.EJEMPLARID AND P.LIBROID = E.LIBROID
INNER JOIN LIBRO L ON E.LIBROID = L.LIBROID
LEFT JOIN REBAJA_MULTA RM ON C.CARRERAID = RM.CARRERAID 
WHERE
    P.FECHA_TERMINO < P.FECHA_ENTREGA 

    AND EXTRACT(YEAR FROM P.FECHA_TERMINO) = EXTRACT(YEAR FROM SYSDATE) - 2
ORDER BY
    P.FECHA_ENTREGA DESC;


-- CASO 3.2 - CREACIÓN DE ÍNDICES PARA OPTIMIZACIÓN

CREATE INDEX IDX_PRESTAMO_FECHAS ON PRESTAMO (FECHA_TERMINO, FECHA_ENTREGA);



-- - INFORME CONTROL_STOCK_LIBROS


-- 1. Crear/Reemplazar objeto secuencia SEQ_CONTROL_STOCK
CREATE OR REPLACE SEQUENCE SEQ_CONTROL_STOCK
START WITH 1
INCREMENT BY 1
NOCACHE;

-- 2. Limpiar y Crear la tabla CONTROL_STOCK_LIBROS 

DROP TABLE CONTROL_STOCK_LIBROS;

CREATE TABLE CONTROL_STOCK_LIBROS (
    ID_CONTROL          NUMBER(10) PRIMARY KEY,
    LIBRO_ID            NUMBER(5),
    NOMBRE_LIBRO        VARCHAR2(70),
    TOTAL_EJEMPLARES    NUMBER(10),
    EN_PRESTAMO         NUMBER(10),
    DISPONIBLES         NUMBER(10),
    PORCENTAJE_PRESTAMO NUMBER(5, 2),
    STOCK_CRITICO       VARCHAR2(1)
);

-- 3. Insertar los datos en la tabla
INSERT INTO CONTROL_STOCK_LIBROS (
    ID_CONTROL,
    LIBRO_ID,
    NOMBRE_LIBRO,
    TOTAL_EJEMPLARES,
    EN_PRESTAMO,
    DISPONIBLES,
    PORCENTAJE_PRESTAMO,
    STOCK_CRITICO
)
SELECT
    SEQ_CONTROL_STOCK.NEXTVAL, 
    L.LIBROID AS LIBRO_ID, 
    L.NOMBRE_LIBRO AS NOMBRE_LIBRO,
    ROUND(COUNT(DISTINCT E.EJEMPLARID)) AS TOTAL_EJEMPLARES, 
    ROUND(COUNT(P.EJEMPLARID)) AS EN_PRESTAMO, 
    ROUND(COUNT(DISTINCT E.EJEMPLARID) - COUNT(P.EJEMPLARID)) AS DISPONIBLES,
    -- Cálculo del Porcentaje
    ROUND( (NVL(COUNT(P.EJEMPLARID), 0) / COUNT(DISTINCT E.EJEMPLARID)) * 100 ) AS PORCENTAJE_PRESTAMO,
    -- Indicador de Stock Crítico
    CASE
        WHEN (COUNT(DISTINCT E.EJEMPLARID) - COUNT(P.EJEMPLARID)) > 2 THEN 'S'
        ELSE 'N'
    END AS STOCK_CRITICO
FROM
    EJEMPLAR_PUB E 
INNER JOIN
    LIBRO_PUB L
    ON E.LIBROID = L.LIBROID
LEFT JOIN
    PRESTAMO_PUB P
    ON E.LIBROID = P.LIBROID AND E.EJEMPLARID = P.EJEMPLARID
    AND P.FECHA_INICIO >= ADD_MONTHS(TRUNC(SYSDATE, 'YEAR'), -24)
    AND P.FECHA_INICIO < TRUNC(SYSDATE, 'YEAR')
    AND P.EMPLEADOID IN (190, 180, 150)
GROUP BY
    L.LIBROID, L.NOMBRE_LIBRO; 
    
COMMIT;

SELECT * FROM CONTROL_STOCK_LIBROS ORDER BY LIBRO_ID;
















