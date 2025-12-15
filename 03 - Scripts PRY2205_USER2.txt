-- USUARIO PRY2205_USER2

-- CASO 02: CREACIÓN DE INFORME
--1. Requerimiento de negocio

-- El informe solo debe considerar los prestamos asociados dos años antes del año
-- actual de ejeción del proceso. Es decir, si se ejecuta en mayo de 2021, la 
-- fecha de proceso será 05/2019

-- Se requiere obtener la id y nombre del libro, la cantidad total de ejemplares,
-- los ejemplares en préstamo y disponibles, el porcentaje de ejemplares en préstamo
-- respecto al total y el indicador de stock crítico.

-- El número correlativo en el informe corresponde a un número incremental que 
-- aumenta cada vez que se inserta una fila en la tabla. 
-- Para ello, crea un objeto secuencia llamado SEQ_CONTROL_STOCK

-- Existe un proceso que valida el stock de los libros. Si existe más de 2 ejemplares
-- disponibles, se asigna el valor 'S' (suficiente stock); en caso contrario se asigna
-- 'N' (stock crítico).

-- El análisis se centrará únicamente en los préstamos gestionados por los empleados
-- cpon identificadores 190, 180, 150

-- REQUERIMIENTO A NIVEL DE SEGURIDAD DE LOS DATOS

-- El suario PRY2205_USER2 está autorizado a construir y consultar este informe
-- Crear el objeto tabla: CONTROL_STOCK_LIBROS
-- La sentencia SQL deberá acceder a las tablas a través de los sinónimos creados en el caso 01
---------------------------------------------------------------------------------

-- Con los requisitos del caso ya identificados, procedo a solicitarle a mi usuario PRY2205_USER1
-- que me indique el nombre de los sinonimos públicos que creo para poder desarrollar el informe

-- Con la identificación del los sinonimos públicos de las tablas que voy a trabajar, procedo
-- a desarrollar el ejercicio.

-- Además le solicito a mi usuario PRY2205_USER1 que me otorgue permisos (Indicados en la pauta),
-- para poder desarrollar la actividad

--NOTA: cree un drop sequence y table, ya que cuando ejecuté el código para corregir errores
-- no me dejaba y me daba un erro. Esto es debido a que ya había creado el objeto secuencia y la tabla
-- así que los eliminé y después lo volví a crear

-- Creación de mis DROP
DROP TABLE CONTROL_STOCK_LIBROS PURGE;
DROP SEQUENCE SEQ_CONTROL_STOCK;

-- Creación de mi objeto secuencia SEQ_CONTROL_STOCK
-- NOTA: Los NOCACHE y NOCYCLE los puse para optimizar el código, no lo hemos visto en clases
-- pero si los pasaron en el curso de oracle y es muy bueno para otimizar el rendimiento la
-- persistencia

CREATE SEQUENCE SEQ_CONTROL_STOCK
START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE; 

-- Creo mi tabla CRONTOL_STOCK_LIBROS
CREATE TABLE CONTROL_STOCK_LIBROS (
    ID_CONTROL           NUMBER,
    FECHA_PROCESO        VARCHAR2(7),
    LIBRO_ID             NUMBER,
    NOMBRE_LIBRO         VARCHAR2(200),
    TOTAL_EJEMPLARES     NUMBER,
    EN_PRESTAMO          NUMBER,
    DISPONIBLES          NUMBER,
    PORCENTAJE_PRESTAMO  NUMBER,
    STOCK_CRITICO        CHAR(1)
);

-- Creo mi INSERT 
INSERT INTO CONTROL_STOCK_LIBROS
SELECT
    SEQ_CONTROL_STOCK.NEXTVAL AS ID_CONTROL,
    TO_CHAR(ADD_MONTHS(TRUNC(SYSDATE,'MM'),-24),'MM/YYYY') AS FECHA_PROCESO,

    L.libroid AS LIBRO_ID,
    L.nombre_libro AS NOMBRE_LIBRO,

    -- uso mis NVL para reemplazar mis valores nulos por cero
    NVL(E.total_ejemplares,0) AS TOTAL_EJEMPLARES,
    NVL(P.en_prestamo,0) AS EN_PRESTAMO,

    NVL(E.total_ejemplares,0) - NVL(P.en_prestamo,0) AS DISPONIBLES,

    ROUND(
        CASE
            WHEN NVL(E.total_ejemplares,0) = 0 THEN 0
            ELSE (NVL(P.en_prestamo,0) / E.total_ejemplares) * 100
        END,2-- El dos es apara indicarle que me muestre dos decimales
    ) AS PORCENTAJE_PRESTAMO,

    CASE
        WHEN (NVL(E.total_ejemplares,0) - NVL(P.en_prestamo,0)) > 2 THEN 'S'
        ELSE 'N'
    END AS STOCK_CRITICO

-- Comienzo a trabajar con mis JOIN para reunir la información solicitada
FROM SPU_LIBRO L

LEFT JOIN (
    SELECT libroid, COUNT(*) AS total_ejemplares
    FROM SPU_EJEMPLAR
    GROUP BY libroid
) E ON E.libroid = L.libroid

LEFT JOIN (
    SELECT libroid, COUNT(*) AS en_prestamo
    FROM SPU_PRESTAMO
    WHERE EXTRACT(YEAR FROM fecha_inicio) = EXTRACT(YEAR FROM SYSDATE) - 2
      AND empleadoid IN (150,180,190)
    GROUP BY libroid
) P ON P.libroid = L.libroid;

COMMIT; -- PONER SIEMPRE EL COMMIT!!!!!!!!! NOTA: perdí dos horas viendo porque me daba error y era por commit :(

-- Realizo mi consulta para generar la tabla solicitada por el ejercicio.
SELECT
    ID_CONTROL,
    LIBRO_ID,
    NOMBRE_LIBRO,
    TOTAL_EJEMPLARES,
    EN_PRESTAMO,
    DISPONIBLES,
    PORCENTAJE_PRESTAMO,
    STOCK_CRITICO
FROM CONTROL_STOCK_LIBROS
ORDER BY LIBRO_ID;

------- CASO 02 CERRADO --------------------------------------------------------
