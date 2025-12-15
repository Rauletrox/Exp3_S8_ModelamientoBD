-- USUARIO ADMIN
-- CASO 01: ESTRATEGIA DE SEGURIDAD

-- Creo mi Usuario Dueño (owner) de la tabla
CREATE USER PRY2205_USER1 -- Nombre de mi usuario
IDENTIFIED BY "PiedadConLaNota123" -- Contraseña
DEFAULT TABLESPACE DATA -- Esto es para indicar donde estará mi data que en este caso es en el espacio por defecto.
TEMPORARY TABLESPACE TEMP -- Esto es para identificar donde irán mis espacios temporales
QUOTA 10M ON DATA; -- Con esto le indico cuanto espacio en memoria pueden usar mis usuarios, en este caso es de 10 megas

-- Una vez que creo mi usuario, le tengo que otorgar un privilegio espécifico que es
-- el inicio de sesión, ya que si no lo hago voy a poder crear a este usuario pero éste
-- no va a poder iniciar sesión para trabajar.

-- Creación de mi inicio de sesión para mi usuario PRY2205_USER1
GRANT CREATE SESSION TO PRY2205_USER1;

-- Debido a que mi usuario PRY2205_USER1 debe poder poblar la Data entre otros privilegios
-- como indica la pauta, es que mejor creo inmediatamente un rol con los privilegios que
-- van a ser asignados al USER1

-- Creación de un ROL
CREATE ROLE PRY2205_ROL_D;

-- Con mi rol creado, comienzo a darle privilegios al rol. En este caso decidí
-- otorgarle los privilegios que se indican en la Tabla 2 al PRY2205_USER1

-- Privilegios entregados al Rol PRY2205_ROL_D
GRANT CREATE TABLE, CREATE INDEXTYPE, CREATE VIEW, CREATE SYNONYM, CREATE PUBLIC SYNONYM TO PRY2205_ROL_D;

-- Con la creación de mi primer rol (ROL_D) y la otorgación de sus privilegios
-- le asigno el rol a mi usuario PRY2205_USER1.

-- Asignación de ROL a usuario PRY2205_USER1
GRANT PRY2205_ROL_D TO PRY2205_USER1;

-- NOTA: DESCONECTARSE DEL USUARIO PRY2205_USER1 Y VOLVER A CONECTARSE PARA QUE 
-- TOME LOS PRIVILEGIOS DEL ROL.

-- Le Voy a otorgar privilegios a mi usuario PRY2205_USER1 para que cree usuarios ya que necesito
-- que éste pueda crear al usuario PRY2205_USER2.
-- Pero estos privilegios los dejé fuera del Rol (de forma directa) ya que creo que es un privilegio
-- que solo pocos usuarios pueden tener y no deberían estar asignados a un rol especifico en
-- particular (es solo una opinion poniendome en un caso real)

-- Asignación de privilegios para crear usuarios
GRANT CREATE USER TO PRY2205_USER1;

-- PERMISOS DE ADMINISTRADOR (WHIT ADMIN OPTIONS)
-- Para que mi usuario PRY2205_USER1 pueda otorgarle permisos a los usuarios que crea
-- para que estos inicien sesión, debo otorgarle permisos de administrador

-- Permisos de Administrador para que el usuario PRY2205_USER1 pueda dar privilegios a los 
-- usuarios que crea para iniciar sesión.
GRANT CREATE SESSION TO PRY2205_USER1 WITH ADMIN OPTION;


-- El ejercicio indica que se debe crear un ROL que usará en el futuro
-- el usuario PRY2205_USER2

-- Con el nuevo usuario creado PRY2205_USER2. le vamos a asignar de forma directa
-- los privilegios que indica el informe.

-- Entregab de privilegios al usuario PRY2205_USER2 para crear Tablas, Secuencias y Disparadores
GRANT CREATE TABLE, CREATE SEQUENCE, CREATE TRIGGER TO PRY2205_USER2;

-- Creación de un ROL para el usuario 2
CREATE ROLE PRY2205_ROL_P;

-- Asignación de ROL a usuario PRY2205_USER2
GRANT PRY2205_ROL_P TO PRY2205_USER2;

-- CASO 02: CREACIÓN DE INFORME --(No interviene en el caso 02)---------
-- CASO 03: OPTIMIZACION DE VISTA SQL --(No interviene en el caso 03) ---

----------------------------------------------------------------------
--       TABLAS CON PERMISOS
-- Ver Tablas con Permisos de SISTEMA
SELECT * FROM DBA_SYS_PRIVS;

-- Como una forma de visualizar los usuarios especificos que deseo
-- saber si tienen privilegios, debo usar una consulta select con 
-- un where de la siguiente forma
SELECT * FROM DBA_SYS_PRIVS WHERE GRANTEE IN ('PRY2205_USER1','PRY2205_USER2', 'PRY2205_ROL_D');


