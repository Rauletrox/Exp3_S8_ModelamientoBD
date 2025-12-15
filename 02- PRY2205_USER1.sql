-- USUARIO PRY2205_USER1
-- CASO 01: ESTRATEGIA DE SEGURIDAD

-- POBLAMIENTO DE DATOS
-- En la parte superior se poblaron los datos de la tabla con el script que se entregó en la actividad

-- CREACIÓN DE UN NUEVO USUARIO
-- Le solicito al usuario ADMIN que me otorgue los privilegios para crear usuarios.
-- Una vez que ya me otorgó el usuario ADMIN los privilegios necesarios para crear un usuario
-- proceso a crear a mi usuario PRY2205_USER2

-- Creación de usuario PRY2205_USER2
CREATE USER PRY2205_USER2 -- Nombre de mi usuario
IDENTIFIED BY "PiedadConLaNota123" -- Contraseña
DEFAULT TABLESPACE DATA -- Esto es para indicar donde estará mi data que en este caso es en el espacio por defecto.
TEMPORARY TABLESPACE TEMP -- Esto es para identificar donde irán mis espacios temporales
QUOTA 5M ON DATA; -- Con esto le indico cuanto espacio en memoria pueden usar mis usuarios, en este caso es de 10 megas

-- Con lo anterior el usuario PRY2205_USER2 está creado, pero ahora debo otorgarle permisos para
-- que pueda iniciar sesión. Esto no lo puedo hacer de forma directa, y el usuario ADMIN me debe
-- Otorgar permisos de administrador (with admin options).

-- Una vez que tengo los permisos de administrado puedo otorgar a mi usuario creado los permisos para iniciar sesión

-- Creación de permiso para iniciar sesión a mi usuario PRY2205_USER2 
GRANT CREATE SESSION TO PRY2205_USER2;

-- Le solicito a mi usuario ADMIN que le entregue permisos de crear secuencias, crear disparadores
-- y crear tablas al USUARIO_USER2

-- Con el objetivo de restringir el acceso a las tablas y poder reconocerlas de forma más
-- rápida (para mi como administrador de este espacio), creo SINONIMOS PRIVADOS para 
-- consultas Internas. Estos los generaré de la siguiente forma: SPRI_nombreTabla

-- Creación de Sinonimos Privados
CREATE SYNONYM SPRI_LIBRO FOR PRY2205_USER1.LIBRO;
CREATE SYNONYM SPRI_PRESTAMO FOR PRY2205_USER1.PRESTAMO;
CREATE SYNONYM SPRI_EJEMPLAR FOR PRY2205_USER1.EJEMPLAR;
CREATE SYNONYM SPRI_EMPLEADO FOR PRY2205_USER1.EMPLEADO;
CREATE SYNONYM SPRI_ALUMNO FOR PRY2205_USER1.ALUMNO;
CREATE SYNONYM SPRI_CARRERA FOR PRY2205_USER1.CARRERA;
CREATE SYNONYM SPRI_REBAJA_MULTA FOR PRY2205_USER1.REBAJA_MULTA;

---------- HASTA AQUÍ SE INTERVIENE PARA EL CASO 01 --------------------------------

-- CASO 02: CREACIÓN DE INFORME
-- Identifico las tablas con la cual el usuario PRY2205_USER2 tendrá interacción. Para que 
-- él pueda tener acceso, genero SINONIMOS PUBLICOS para que él pueda acceder y de esa forma
-- realizar su trabajo de creación del informe.
-- Para la creación de los sinonimos públicos, identifiqué las tablas de la siguiente forma
-- SPU_nombreTabla.

-- Creación de Sinonimos Públicos
CREATE PUBLIC SYNONYM SPU_LIBRO FOR PRY2205_USER1.LIBRO;
CREATE PUBLIC SYNONYM SPU_PRESTAMO FOR PRY2205_USER1.PRESTAMO;
CREATE PUBLIC SYNONYM SPU_EJEMPLAR FOR PRY2205_USER1.EJEMPLAR;
CREATE PUBLIC SYNONYM SPU_EMPLEADO FOR PRY2205_USER1.EMPLEADO;
CREATE PUBLIC SYNONYM SPU_ALUMNO FOR PRY2205_USER1.ALUMNO;
CREATE PUBLIC SYNONYM SPU_CARRERA FOR PRY2205_USER1.CARRERA;
CREATE PUBLIC SYNONYM SPU_REBAJA_MULTA FOR PRY2205_USER1.REBAJA_MULTA;

-- Le doy permisos al ROL para ver las tablas reales
GRANT SELECT ON PRY2205_USER1.LIBRO TO PRY2205_ROL_P;
GRANT SELECT ON PRY2205_USER1.EJEMPLAR TO PRY2205_ROL_P;
GRANT SELECT ON PRY2205_USER1.PRESTAMO TO PRY2205_ROL_P;
GRANT SELECT ON PRY2205_USER1.REBAJA_MULTA TO PRY2205_ROL_P;

---------- HASTA AQUÍ INTERVIENE PARA EL CASO 02 -----------------------------------

-- CASO 03: OPTIMIZACIÓN DE SENTENCIAS SQL
-- CASO 03.1: CREACIÓN DE VISTAS
-- Requerimiento del negocio

-- El informe debe mostrar el identificador de cada prestamo, el nombre completo del alumno, 
-- nombre de la carrera, código y precio del libro prestado, 
-- las fechas en las que el préstamo debía ser devuelto y cuando efectivamente 
-- fue entregado calculando los días de atraso en la entrega.

-- Se calculará una multa para el atraso en la entrega calculando el 3% del valor del libro
-- por cáda día de atraso

-- El informe solo debe incluir préstamos con fech de término de hace 2 años. 
-- Es decir, si el proceso se ejecuta en el año 2023, debe mostrar los préstamos terminados en el año 2021

-- Además, se debe incluir solamente los préstamos cuya fecha de término es menor a la fecha de entrega, 
-- es decir, aquellos libros entregados con atraso.

-- NOTA: Existe convenio especial con la carrera Ingeniería en Prevención de Riesgos, Gastronomía,
-- Publicidad y Diseño Industrial. Este convenio consiste en efectuar una rebaja a la Multa que se les cobre 
-- a los alumnos. Los porcentajes de descuento para esta carreras en convenio están definidos en 
-- la tabla (ver la tabla en la guía)

-- Requerimiento a nivel de seguridad de los datos
-- El usuario PRY2205_USER1 está autorizado a construir u consultar este informe.
-- Crear el objetio vista de lectura: VW_DETALLE_MULTAS
-- LA sentencia SQL debe acceder a las tabla a través de los sinonimos creados en el caso 1
-------------------------------------------------------------------------------------------

-- Comenzamos con la creación de nuestra vista VW_DETALLE_MULTAS
-- En nuestra vista, vamos a hacer uso de los SINONIMOS PRIVADOS para desarrollar el requerimiento

CREATE OR REPLACE VIEW VW_DETALLE_MULTAS AS
SELECT
    SPRI_PRESTAMO.prestamoid AS ID_PRESTAMO,
    SPRI_ALUMNO.nombre ||' '||SPRI_ALUMNO.apaterno AS NOMBRE_ALUMNO,
    SPRI_CARRERA.descripcion AS NOMBRE_CARRERA,
    SPRI_LIBRO.libroid AS ID_LIBRO,
    TO_CHAR(SPRI_LIBRO.precio, 'L99G999G999') AS VALOR_LIBRO, --Lo formateo para que me entrege el formato en pesos con signo de la moneda local
    SPRI_PRESTAMO.fecha_termino,
    SPRI_PRESTAMO.fecha_entrega,
    
    -- Cálculo interno, usando sinonimos privados
    (SPRI_PRESTAMO .fecha_entrega - SPRI_PRESTAMO.fecha_termino) AS DIAS_ATRASO,
    
    -- Realizo el calculo del valor de la multa y uso un TO_CHAR para formatear el resultado.
    TO_CHAR(
    ROUND(
        (SPRI_LIBRO.precio*0.03)*(SPRI_PRESTAMO.fecha_entrega - SPRI_PRESTAMO.fecha_termino)),'L99G999G999')
        AS VALOR_MULTA,
    
    -- Envolveré mi NVL para dividirlo por 100 ya que en la tabla se debe mostrar el valor del 
    -- % de descuento como si estuviera siendo dividido por 100 (100%)
    (NVL(SPRI_REBAJA_MULTA.porc_rebaja_multa,0)/100) AS PORCENTAJE_REBAJA_MULTA,
    
    TO_CHAR(
    ROUND(
    ROUND((SPRI_LIBRO.precio*0.03)*(SPRI_PRESTAMO.fecha_entrega - SPRI_PRESTAMO.fecha_termino))*(
            1 - NVL(SPRI_REBAJA_MULTA.porc_rebaja_multa,0)/100)),'L99G999G999') AS VALOR_REBAJADO

FROM SPRI_PRESTAMO

JOIN SPRI_ALUMNO ON SPRI_PRESTAMO.alumnoid = SPRI_ALUMNO.alumnoid
JOIN SPRI_CARRERA ON SPRI_ALUMNO.carreraid = SPRI_CARRERA.carreraid
JOIN SPRI_LIBRO ON SPRI_PRESTAMO.LIBROID = SPRI_LIBRO.libroid

LEFT JOIN SPRI_REBAJA_MULTA ON SPRI_ALUMNO.carreraid = SPRI_REBAJA_MULTA.carreraid

WHERE
    EXTRACT(YEAR FROM SPRI_PRESTAMO.fecha_termino) = EXTRACT(YEAR FROM SYSDATE)-2
    AND SPRI_PRESTAMO.fecha_entrega>SPRI_PRESTAMO.fecha_termino
    
ORDER BY SPRI_PRESTAMO.fecha_entrega DESC;

-- Realizo la consulta SQL para visualizar mi vista creada    
SELECT *
FROM VW_DETALLE_MULTAS
ORDER BY FECHA_ENTREGA DESC;

------- CASO 3.1 CERRADO --------------------------------------------------------
-- CASO 03.2: CREACIÓN DE INDICES
-- Los requisitos a nivel rendimiento:

-- Mejorar el rendimiento de la vista VW_DETALLE_MULTAS creando índices adecuados 
-- haciendo uso del plan de ejecución.
-- Una vez que hayas terminado de analizar el plan de ejecución, debes crear 
-- un índice que mejore el plan de ejecución de la sentencia SQL de la vista VW_DETALLE_MULTAS

-- Requerimiento a nivel de seguridad de los datos
-- El usuario PRY2205_USER1 está encargado de construir indices.
-- Crear los índices necesarios para mejorar el plan de ejecución de la sentencia SQL de la vista
-- VW_DETALLE_MULTAS

-- Crearé los INDICES sobre las tablas reales ya que no se pueden hacer indices usando sinonimos.
CREATE INDEX IDX_PRESTAMO_FECHA_TERM ON PRY2205_USER1.PRESTAMO(fecha_termino);
CREATE INDEX IDX_PRESTAMO_TERM_LIBRO ON PRY2205_USER1.PRESTAMO(fecha_termino, libroid);
CREATE INDEX IDX_ALUMNO_CARRERA ON PRY2205_USER1.ALUMNO(carreraid);
