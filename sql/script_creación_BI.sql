USE GD1C2025
GO
 
--========================================================================================================| CREACION DE TABLAS DE DIMENSIONES
 
PRINT 'Creando tablas de dimensiones...';
 
CREATE TABLE BESTIAS_ALGORITMICAS.Bi_Dim_Tiempo (
	tiempo_id BIGINT PRIMARY KEY IDENTITY(1, 1),
	tiempo_anio BIGINT,
	tiempo_mes NVARCHAR(50),
    tiempo_cuatrimestre INT,
	UNIQUE(tiempo_anio, tiempo_cuatrimestre, tiempo_mes)
);
 
CREATE TABLE BESTIAS_ALGORITMICAS.Bi_Dim_Ubicacion (
	ubicacion_id BIGINT PRIMARY KEY IDENTITY(1, 1),
	ubicacion_provincia NVARCHAR(255),
    ubicacion_localidad NVARCHAR(255)
);
 
CREATE TABLE BESTIAS_ALGORITMICAS.Bi_Dim_Rango_Etario (
	rango_etario_id BIGINT PRIMARY KEY,
	rango_etario_edad NVARCHAR(255)
);
 
CREATE TABLE BESTIAS_ALGORITMICAS.Bi_Dim_Material (
	material_id BIGINT PRIMARY KEY,
	material_tipo NVARCHAR(255)
);
 
CREATE TABLE BESTIAS_ALGORITMICAS.Bi_Dim_Sillon_Modelo (
	sillon_modelo_codigo BIGINT PRIMARY KEY,
	sillon_modelo_nombre NVARCHAR(255)
);
 
CREATE TABLE BESTIAS_ALGORITMICAS.Bi_Dim_Sucursal (
	sucursal_id BIGINT PRIMARY KEY,
    sucursal_ubicacion_id BIGINT
);
 
CREATE TABLE BESTIAS_ALGORITMICAS.Bi_Dim_Estado (
	estado_id BIGINT PRIMARY KEY,
	estado_tipo NVARCHAR (255)
);
 
CREATE TABLE BESTIAS_ALGORITMICAS.Bi_Dim_Turno_Venta (
	turno_venta_id BIGINT PRIMARY KEY,
	turno_venta_hora NVARCHAR(50)
);
 
PRINT 'Fin de la creacion de tablas de dimensiones.';
 
--========================================================================================================| CREACION DE TABLAS DE HECHOS
 
PRINT 'Creando tablas de hechos...';

-------------------------------------------------------------------------| Facturacion
CREATE TABLE BESTIAS_ALGORITMICAS.BI_Hecho_Facturacion (
    tiempo_id BIGINT NOT NULL
        FOREIGN KEY REFERENCES BESTIAS_ALGORITMICAS.Bi_Dim_Tiempo(tiempo_id),
    sucursal_id BIGINT NOT NULL
        FOREIGN KEY REFERENCES BESTIAS_ALGORITMICAS.Bi_Dim_Sucursal(sucursal_id),
    modelo_sillon_id BIGINT NOT NULL
        FOREIGN KEY REFERENCES BESTIAS_ALGORITMICAS.Bi_Dim_Sillon_Modelo(sillon_modelo_codigo),
    rango_etario_id BIGINT NOT NULL
        FOREIGN KEY REFERENCES BESTIAS_ALGORITMICAS.Bi_Dim_Rango_Etario(rango_etario_id),
    turno_venta_id BIGINT NOT NULL
        FOREIGN KEY REFERENCES BESTIAS_ALGORITMICAS.Bi_Dim_Turno_Venta(turno_venta_id),

    total_facturado DECIMAL(18,2) NOT NULL,
    cantidad_facturas INT NOT NULL,
    cantidad_productos_vendidos INT NOT NULL,
    total_dias_fabricacion DECIMAL(18,2) NULL,

    CONSTRAINT PK_Hecho_Facturacion PRIMARY KEY (
        tiempo_id,
        sucursal_id,
        modelo_sillon_id,
        rango_etario_id,
        turno_venta_id
    )
);

-------------------------------------------------------------------------| Compras
CREATE TABLE BESTIAS_ALGORITMICAS.BI_Hecho_Compras (
    tiempo_id BIGINT NOT NULL
        FOREIGN KEY REFERENCES BESTIAS_ALGORITMICAS.Bi_Dim_Tiempo(tiempo_id),
    sucursal_id BIGINT NOT NULL
        FOREIGN KEY REFERENCES BESTIAS_ALGORITMICAS.Bi_Dim_Sucursal(sucursal_id),
    material_id BIGINT NOT NULL
        FOREIGN KEY REFERENCES BESTIAS_ALGORITMICAS.Bi_Dim_Material(material_id),

    monto_total_comprado DECIMAL(18,2) NOT NULL,
    cantidad_compras INT NOT NULL,

    CONSTRAINT PK_Hecho_Compras PRIMARY KEY (
        tiempo_id,
        sucursal_id,
        material_id
    )
);

-------------------------------------------------------------------------| Envios
CREATE TABLE BESTIAS_ALGORITMICAS.BI_Hecho_Envios (
    tiempo_id BIGINT NOT NULL
        FOREIGN KEY REFERENCES BESTIAS_ALGORITMICAS.Bi_Dim_Tiempo(tiempo_id),
    ubicacion_destino_id  BIGINT NOT NULL
        FOREIGN KEY REFERENCES BESTIAS_ALGORITMICAS.Bi_Dim_Ubicacion(ubicacion_id),
    sucursal_id BIGINT NOT NULL
        FOREIGN KEY REFERENCES BESTIAS_ALGORITMICAS.Bi_Dim_Sucursal(sucursal_id),

    total_envios INT NOT NULL,
    envios_a_tiempo INT NOT NULL,
    monto_total_envios DECIMAL(18,2) NOT NULL,

    CONSTRAINT PK_Hecho_Envios PRIMARY KEY (
        tiempo_id,
        ubicacion_destino_id,
        sucursal_id
    )
);


-------------------------------------------------------------------------| Pedidos
CREATE TABLE BESTIAS_ALGORITMICAS.BI_Hecho_Pedidos (
    tiempo_id BIGINT NOT NULL
        FOREIGN KEY REFERENCES BESTIAS_ALGORITMICAS.Bi_Dim_Tiempo(tiempo_id),
    sucursal_id BIGINT NOT NULL
        FOREIGN KEY REFERENCES BESTIAS_ALGORITMICAS.Bi_Dim_Sucursal(sucursal_id),
    estado_pedido_id BIGINT NOT NULL
        FOREIGN KEY REFERENCES BESTIAS_ALGORITMICAS.Bi_Dim_Estado(estado_id),
    turno_venta_id BIGINT NOT NULL
        FOREIGN KEY REFERENCES BESTIAS_ALGORITMICAS.Bi_Dim_Turno_Venta(turno_venta_id),

    cantidad_pedidos INT NOT NULL,
    cantidad_productos_pedidos  INT NOT NULL,

    CONSTRAINT PK_Hecho_Pedidos PRIMARY KEY (
        tiempo_id,
        sucursal_id,
        estado_pedido_id,
        turno_venta_id
    )
);

PRINT 'Fin de la creacion de tablas de hechos.';

--========================================================================================================| Funciones Extras

-------------------------------------------------------------------------| Obtener Cuatrimestre
IF OBJECT_ID('BESTIAS_ALGORITMICAS.fn_ObtenerCuatrimestre', 'FN') IS NOT NULL
    DROP FUNCTION BESTIAS_ALGORITMICAS.fn_ObtenerCuatrimestre;
GO
CREATE FUNCTION BESTIAS_ALGORITMICAS.fn_ObtenerCuatrimestre (
    @fecha DATETIME2
)
RETURNS INT
AS
BEGIN
    DECLARE @cuatrimestre INT;

    IF @fecha IS NULL
        SET @cuatrimestre = NULL;
    ELSE
        SET @cuatrimestre = 
            CASE 
                WHEN MONTH(@fecha) BETWEEN 1 AND 4 THEN 1
                WHEN MONTH(@fecha) BETWEEN 5 AND 8 THEN 2
                ELSE 3
            END;

    RETURN @cuatrimestre;
END;
GO

-------------------------------------------------------------------------| Obtener Turno Venta
IF OBJECT_ID('BESTIAS_ALGORITMICAS.fn_ObtenerTurnoVenta', 'FN') IS NOT NULL
    DROP FUNCTION BESTIAS_ALGORITMICAS.fn_ObtenerTurnoVenta;
GO
CREATE FUNCTION BESTIAS_ALGORITMICAS.fn_ObtenerTurnoVenta (
    @hora TIME
)
RETURNS INT
AS
BEGIN
    DECLARE @turno INT;

    IF @hora IS NULL
        SET @turno = NULL;
    ELSE IF @hora >= '08:00:00' AND @hora < '14:00:00'
        SET @turno = 1;
    ELSE IF @hora >= '14:00:00' AND @hora <= '20:00:00'
        SET @turno = 2;
    ELSE
        SET @turno = NULL;

    RETURN @turno;
END;
GO

-------------------------------------------------------------------------| Obtener Rango Etario
IF OBJECT_ID('BESTIAS_ALGORITMICAS.fn_ObtenerRangoEtario', 'FN') IS NOT NULL
    DROP FUNCTION BESTIAS_ALGORITMICAS.fn_ObtenerRangoEtario;
GO
CREATE FUNCTION BESTIAS_ALGORITMICAS.fn_ObtenerRangoEtario (
    @fechaNacimiento DATE,
    @fechaReferencia DATE
)
RETURNS BIGINT
AS
BEGIN
    DECLARE @edad INT = DATEDIFF(YEAR, @fechaNacimiento, @fechaReferencia);
    DECLARE @rango_id BIGINT;

    IF @edad < 25
        SET @rango_id = 1;
    ELSE IF @edad BETWEEN 25 AND 35
        SET @rango_id = 2;
    ELSE IF @edad BETWEEN 36 AND 50
        SET @rango_id = 3;
    ELSE
        SET @rango_id = 4;

    RETURN @rango_id;
END;
GO

--========================================================================================================| Migrar Datos a Tablas de Dimensiones
PRINT 'Migrando Datos...';
-------------------------------------------------------------------------| Turno Venta
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Turno_Venta', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Turno_Venta;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Turno_Venta
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Bi_Dim_Turno_Venta (turno_venta_id, turno_venta_hora) VALUES
    (1, '08:00 - 14:00'),
    (2, '14:00 - 20:00');
END;
GO

-------------------------------------------------------------------------| Tiempo

IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Tiempo', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Tiempo;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Tiempo
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Bi_Dim_Tiempo (
        tiempo_anio,
        tiempo_cuatrimestre,
        tiempo_mes
    )
    SELECT DISTINCT
        YEAR(fecha) AS tiempo_anio,
        BESTIAS_ALGORITMICAS.fn_ObtenerCuatrimestre(fecha) AS tiempo_cuatrimestre,
        DATENAME(MONTH, fecha) AS tiempo_mes
    FROM (
        SELECT pedido_fecha AS fecha FROM BESTIAS_ALGORITMICAS.Pedido WHERE pedido_fecha IS NOT NULL
        UNION
        SELECT compra_fecha AS fecha FROM BESTIAS_ALGORITMICAS.Compra WHERE compra_fecha IS NOT NULL
        UNION
        SELECT factura_fecha AS fecha FROM BESTIAS_ALGORITMICAS.Factura WHERE factura_fecha IS NOT NULL
        UNION
        SELECT envio_fecha_programada AS fecha FROM BESTIAS_ALGORITMICAS.Envio WHERE envio_fecha_programada IS NOT NULL
        UNION
        SELECT envio_fecha AS fecha FROM BESTIAS_ALGORITMICAS.Envio WHERE envio_fecha IS NOT NULL
    ) AS fechas_unificadas;
END;
GO

-------------------------------------------------------------------------| Material
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Material', 'P') IS NOT NULL
	DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Material;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Material
AS
BEGIN
	INSERT INTO BESTIAS_ALGORITMICAS.Bi_Dim_Material (
    	material_id,
    	material_tipo
	)
	SELECT
   	material_tipo_id,
    material_tipo
	FROM BESTIAS_ALGORITMICAS.Material_Tipo
END;
GO

---------------------------------------------------------------------------| Sucursal
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Sucursal', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Sucursal;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Sucursal
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Bi_Dim_Sucursal (
        sucursal_id,
        sucursal_ubicacion_id
    )
    SELECT DISTINCT
        s.sucursal_NroSucursal,
        u.ubicacion_id
    FROM BESTIAS_ALGORITMICAS.Sucursal s
        JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Ubicacion u
            ON s.sucursal_localidad = u.ubicacion_localidad
            AND s.sucursal_provincia = u.ubicacion_provincia;
END;
GO

---------------------------------------------------------------------------| Rango Etario
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Rango_Etario', 'P') IS NOT NULL
	DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Rango_Etario;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Rango_Etario
AS
BEGIN
	INSERT INTO BESTIAS_ALGORITMICAS.Bi_Dim_Rango_Etario (
    	rango_etario_id,
        rango_etario_edad
	)
	VALUES
    	(1, '<25'),
    	(2, '25-35'),
    	(3, '35-50'),
    	(4, '>50');
END;
GO

---------------------------------------------------------------------------| Modelo Sillon
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Sillon_Modelo', 'P') IS NOT NULL
	DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Sillon_Modelo;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Sillon_Modelo
AS
BEGIN
	INSERT INTO BESTIAS_ALGORITMICAS.Bi_Dim_Sillon_Modelo (
    	sillon_modelo_codigo,
        sillon_modelo_nombre
	)
	SELECT
       sillon_modelo_codigo,
       sillon_modelo_nombre
	FROM BESTIAS_ALGORITMICAS.Sillon_Modelo
END;
GO

---------------------------------------------------------------------------| Ubicacion
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Ubicacion', 'P') IS NOT NULL
	DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Ubicacion;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Ubicacion
AS
BEGIN
	INSERT INTO BESTIAS_ALGORITMICAS.Bi_Dim_Ubicacion (
        ubicacion_provincia,
        ubicacion_localidad
    )
    SELECT DISTINCT 
        cliente_provincia,
        cliente_localidad
    FROM BESTIAS_ALGORITMICAS.Cliente
    UNION
    SELECT DISTINCT 
        sucursal_provincia,
        sucursal_localidad
    FROM BESTIAS_ALGORITMICAS.Sucursal;
END;
GO

---------------------------------------------------------------------------| Estado
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Estado', 'P') IS NOT NULL
DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Estado;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Estado
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Bi_Dim_Estado (
        estado_id,
        estado_tipo
    )
    SELECT estado_id, estado_tipo
    FROM BESTIAS_ALGORITMICAS.Estado;
END;
GO


--========================================================================================================| Migrar Datos a Tablas de Hechos

---------------------------------------------------------------------------| Compras
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Bi_Hecho_Compras', 'P') IS NOT NULL
	DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Hecho_Compras;
GO

CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Hecho_Compras
AS
BEGIN
	INSERT INTO BESTIAS_ALGORITMICAS.Bi_Hecho_Compras (
    	tiempo_id,
    	sucursal_id,
    	material_id,
    	monto_total_comprado,
    	cantidad_compras
	)
	SELECT
    	t.tiempo_id,
    	s.sucursal_id,
    	mt.material_tipo_id AS material_id,
    	SUM(dc.detalle_compra_subtotal) AS monto_total_comprado,
    	COUNT(DISTINCT dc.detalle_compra_numero) AS cantidad_compras
	FROM BESTIAS_ALGORITMICAS.Compra c
	    JOIN BESTIAS_ALGORITMICAS.Detalle_Compra dc
		    ON c.compra_numero = dc.compra_numero
	    JOIN BESTIAS_ALGORITMICAS.Material m
		    ON dc.material_id = m.material_id
	    JOIN BESTIAS_ALGORITMICAS.Material_Tipo mt
		    ON m.material_tipo_id = mt.material_tipo_id
	-- Dimensiónes
	    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Tiempo t
		    ON t.tiempo_anio = YEAR(c.compra_fecha)
		    AND t.tiempo_mes = DATENAME(MONTH, c.compra_fecha)
		    AND t.tiempo_cuatrimestre = BESTIAS_ALGORITMICAS.fn_ObtenerCuatrimestre(c.compra_fecha)
	    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Sucursal s
		    ON s.sucursal_id = c.sucursal_NroSucursal
	GROUP BY
    	t.tiempo_id,
    	s.sucursal_id,
    	mt.material_tipo_id;
END;
GO

---------------------------------------------------------------------------| Facturacion
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Bi_Hecho_Facturacion', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Hecho_Facturacion;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Hecho_Facturacion
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.BI_Hecho_Facturacion (
        tiempo_id,
        sucursal_id,
        modelo_sillon_id,
        rango_etario_id,
        turno_venta_id,
        total_facturado,
        cantidad_facturas,
        cantidad_productos_vendidos,
        total_dias_fabricacion
    )
    SELECT
        t.tiempo_id,
        suc.sucursal_id,
        sm.sillon_modelo_codigo,
        BESTIAS_ALGORITMICAS.fn_ObtenerRangoEtario(c.cliente_fechaNacimiento, f.factura_fecha) AS rango_etario_id,
        tv.turno_venta_id,
        SUM(df.detalle_factura_subtotal) AS total_facturado,
        COUNT(DISTINCT df.detalle_factura_id) AS cantidad_facturas,
        SUM(dp.detalle_pedido_cantidad) AS cantidad_productos_vendidos,
        SUM(DATEDIFF(DAY, p.pedido_fecha, f.factura_fecha)) AS total_dias_fabricacion
    FROM BESTIAS_ALGORITMICAS.Factura f
    JOIN BESTIAS_ALGORITMICAS.Detalle_Factura df
        ON f.factura_numero = df.factura_numero
    JOIN BESTIAS_ALGORITMICAS.Detalle_Pedido dp
        ON dp.detalle_pedido_id = df.detalle_pedido_id
    JOIN BESTIAS_ALGORITMICAS.Pedido p
        ON dp.pedido_numero = p.pedido_numero
    JOIN BESTIAS_ALGORITMICAS.Sillon s
        ON dp.sillon_codigo = s.sillon_codigo
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Sillon_Modelo sm
        ON s.sillon_modelo_codigo = sm.sillon_modelo_codigo
    JOIN BESTIAS_ALGORITMICAS.Cliente c
        ON f.cliente_dni = c.cliente_dni
    -- Dimensiónes
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Tiempo t
        ON t.tiempo_anio = YEAR(f.factura_fecha)
        AND t.tiempo_mes = DATENAME(MONTH, f.factura_fecha)
        AND t.tiempo_cuatrimestre = BESTIAS_ALGORITMICAS.fn_ObtenerCuatrimestre(f.factura_fecha)
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Sucursal suc
        ON suc.sucursal_id = f.sucursal_NroSucursal
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Turno_Venta tv
        ON tv.turno_venta_id = BESTIAS_ALGORITMICAS.fn_ObtenerTurnoVenta(f.factura_fecha)
    GROUP BY
        t.tiempo_id,
        suc.sucursal_id,
        sm.sillon_modelo_codigo,
        BESTIAS_ALGORITMICAS.fn_ObtenerRangoEtario(c.cliente_fechaNacimiento, f.factura_fecha),
        tv.turno_venta_id;
END;
GO

---------------------------------------------------------------------------| Envios
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Bi_Hecho_Envios', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Hecho_Envios;
GO

CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Hecho_Envios
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.BI_Hecho_Envios (
        tiempo_id,
        ubicacion_destino_id,
        sucursal_id,
        total_envios,
        envios_a_tiempo,
        monto_total_envios
    )
    SELECT
        t.tiempo_id,
        u.ubicacion_id,
        bs.sucursal_id,
        COUNT(e.envio_numero) AS total_envios,
        SUM(CASE WHEN e.envio_fecha <= e.envio_fecha_programada THEN 1 ELSE 0 END) AS envios_a_tiempo,
        SUM(e.envio_total) AS monto_total_envios
    FROM BESTIAS_ALGORITMICAS.Envio e
    JOIN BESTIAS_ALGORITMICAS.Factura f
        ON e.factura_numero = f.factura_numero
    JOIN BESTIAS_ALGORITMICAS.Detalle_Factura df
        ON df.factura_numero = f.factura_numero
    JOIN BESTIAS_ALGORITMICAS.Detalle_Pedido dp
        ON dp.detalle_pedido_id = df.detalle_pedido_id
    JOIN BESTIAS_ALGORITMICAS.Pedido p
        ON p.pedido_numero = dp.pedido_numero
    JOIN BESTIAS_ALGORITMICAS.Cliente c
        ON p.cliente_dni = c.cliente_dni
    -- Dimensiónes
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Ubicacion u
        ON u.ubicacion_provincia = c.cliente_provincia
       AND u.ubicacion_localidad = c.cliente_localidad
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Sucursal bs
        ON bs.sucursal_id = f.sucursal_NroSucursal
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Tiempo t
        ON t.tiempo_anio = YEAR(e.envio_fecha)
       AND t.tiempo_cuatrimestre = BESTIAS_ALGORITMICAS.fn_ObtenerCuatrimestre(e.envio_fecha)
       AND t.tiempo_mes = DATENAME(MONTH, e.envio_fecha)
    WHERE
        p.estado_id = (SELECT estado_id FROM BESTIAS_ALGORITMICAS.Bi_Dim_Estado WHERE estado_tipo='ENTREGADO')
        AND e.envio_fecha IS NOT NULL
        AND e.envio_fecha_programada IS NOT NULL
    GROUP BY
        t.tiempo_id,
        u.ubicacion_id,
        bs.sucursal_id;
END;
GO

---------------------------------------------------------------------------| Pedidos
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Bi_Hecho_Pedido', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Hecho_Pedido;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Bi_Hecho_Pedido
AS
BEGIN

    WITH FacturaUltimaPorPedido AS (
        SELECT 
            p.pedido_numero,
            MAX(f.factura_fecha) AS factura_fecha
        FROM BESTIAS_ALGORITMICAS.Pedido p
        JOIN BESTIAS_ALGORITMICAS.Detalle_Pedido dp
            ON p.pedido_numero = dp.pedido_numero
        JOIN BESTIAS_ALGORITMICAS.Detalle_Factura df
            ON dp.detalle_pedido_id = df.detalle_pedido_id
        JOIN BESTIAS_ALGORITMICAS.Factura f
            ON df.factura_numero = f.factura_numero
        GROUP BY p.pedido_numero
    )
    INSERT INTO BESTIAS_ALGORITMICAS.BI_Hecho_Pedidos (
        tiempo_id,
        sucursal_id,
        estado_pedido_id,
        turno_venta_id,
        cantidad_pedidos,
        cantidad_productos_pedidos
    )
    SELECT
        t.tiempo_id,
        s.sucursal_id,
        p.estado_id,
        BESTIAS_ALGORITMICAS.fn_ObtenerTurnoVenta(p.pedido_fecha) AS turno_venta_id,
        COUNT(DISTINCT p.pedido_numero) AS cantidad_pedidos,
        SUM(dp.detalle_pedido_cantidad) AS cantidad_productos_pedidos
    FROM BESTIAS_ALGORITMICAS.Pedido p
    JOIN BESTIAS_ALGORITMICAS.Detalle_Pedido dp
        ON p.pedido_numero = dp.pedido_numero
    -- Dimensiónes
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Sucursal s
        ON p.sucursal_NroSucursal = s.sucursal_id
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Tiempo t
        ON t.tiempo_anio = YEAR(p.pedido_fecha)
        AND t.tiempo_cuatrimestre = BESTIAS_ALGORITMICAS.fn_ObtenerCuatrimestre(p.pedido_fecha)
        AND t.tiempo_mes = DATENAME(MONTH, p.pedido_fecha)
    GROUP BY
        t.tiempo_id,
        s.sucursal_id,
        p.estado_id,
        BESTIAS_ALGORITMICAS.fn_ObtenerTurnoVenta(p.pedido_fecha);
END;
GO

--========================================================================================================| Vistas

--------------------------------------------------------------------------- 1| Ganancias mensuales sucursales
CREATE VIEW BESTIAS_ALGORITMICAS.BI_Vista_Ganancias AS 
    SELECT
        t.tiempo_anio,
        t.tiempo_mes,
        us.ubicacion_provincia as sucursal_provincia,
        us.ubicacion_localidad as sucursal_localidad,
        ISNULL(f.total_facturado, 0) - ISNULL(c.total_comprado, 0) AS ganancia
    FROM BESTIAS_ALGORITMICAS.Bi_Dim_Tiempo t
    CROSS JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Sucursal s
    LEFT JOIN (
        SELECT tiempo_id, sucursal_id, SUM(total_facturado) AS total_facturado
        FROM BESTIAS_ALGORITMICAS.BI_Hecho_Facturacion
        GROUP BY tiempo_id, sucursal_id
    ) f ON f.tiempo_id = t.tiempo_id AND f.sucursal_id = s.sucursal_id
    LEFT JOIN (
        SELECT tiempo_id, sucursal_id, SUM(monto_total_comprado) AS total_comprado
        FROM BESTIAS_ALGORITMICAS.BI_Hecho_Compras
        GROUP BY tiempo_id, sucursal_id
    ) c ON c.tiempo_id = t.tiempo_id AND c.sucursal_id = s.sucursal_id
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Ubicacion us 
        ON s.sucursal_ubicacion_id = us.ubicacion_id;
GO
--------------------------------------------------------------------------- 2| Factura promedio mensual
CREATE VIEW BESTIAS_ALGORITMICAS.BI_Vista_FacturaPromedioMensual AS
    SELECT
        t.tiempo_anio,
        t.tiempo_cuatrimestre,
        us.ubicacion_provincia as sucursal_localidad,
        CASE WHEN SUM(f.cantidad_facturas) > 0 THEN SUM(f.total_facturado) / SUM(f.cantidad_facturas) ELSE 0 END AS factura_promedio
    FROM BESTIAS_ALGORITMICAS.BI_Hecho_Facturacion f
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Tiempo t
        ON f.tiempo_id = t.tiempo_id
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Sucursal s
        ON f.sucursal_id = s.sucursal_id
     JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Ubicacion us 
        ON s.sucursal_ubicacion_id = us.ubicacion_id
    GROUP BY
        t.tiempo_anio,
        t.tiempo_cuatrimestre,
        us.ubicacion_provincia;
GO

--------------------------------------------------------------------------- 3| Rendimiento de modelos
CREATE VIEW BESTIAS_ALGORITMICAS.BI_Vista_RendimientoModelos AS
WITH ModelosAgrupados AS (
    SELECT
        t.tiempo_anio,
        t.tiempo_cuatrimestre,
        us.ubicacion_localidad as sucursal_localidad,
        r.rango_etario_edad,
        m.sillon_modelo_nombre,
        SUM(f.cantidad_productos_vendidos) AS total_sillones
    FROM BESTIAS_ALGORITMICAS.BI_Hecho_Facturacion f
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Tiempo t
        ON f.tiempo_id = t.tiempo_id
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Sucursal s
        ON f.sucursal_id = s.sucursal_id
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Ubicacion us 
        ON s.sucursal_ubicacion_id = us.ubicacion_id
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Rango_Etario r
        ON f.rango_etario_id = r.rango_etario_id
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Sillon_Modelo m
        ON f.modelo_sillon_id = m.sillon_modelo_codigo
    GROUP BY
        t.tiempo_anio,
        t.tiempo_cuatrimestre,
        us.ubicacion_localidad,
        r.rango_etario_edad,
        m.sillon_modelo_nombre
),
ModelosConRanking AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY 
                tiempo_anio, 
                tiempo_cuatrimestre, 
                sucursal_localidad, 
                rango_etario_edad
            ORDER BY 
                total_sillones DESC
        ) AS rn
    FROM ModelosAgrupados
)
SELECT
    tiempo_anio,
    tiempo_cuatrimestre,
    sucursal_localidad,
    rango_etario_edad,
    sillon_modelo_nombre,
    total_sillones AS cantidad_sillones
FROM ModelosConRanking
WHERE rn <= 3;
GO

--------------------------------------------------------------------------- 4| Volumen de pedidos
CREATE VIEW BESTIAS_ALGORITMICAS.BI_Vista_VolumenPedidos AS
    WITH TodasLasCombinaciones AS (
        SELECT
            t.tiempo_id,
            t.tiempo_anio,
            t.tiempo_mes,
            s.sucursal_id,
            us.ubicacion_provincia as sucursal_provincia,
            us.ubicacion_localidad as sucursal_localidad,
            v.turno_venta_id,
            v.turno_venta_hora
        FROM BESTIAS_ALGORITMICAS.Bi_Dim_Tiempo t
        CROSS JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Sucursal s
        CROSS JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Turno_Venta v
        JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Ubicacion us 
            ON s.sucursal_ubicacion_id = us.ubicacion_id

    )
    SELECT
        c.tiempo_anio,
        c.tiempo_mes,
        c.sucursal_provincia,
        c.sucursal_localidad,
        c.turno_venta_hora,
        ISNULL(SUM(p.cantidad_pedidos), 0) AS total_pedidos
    FROM TodasLasCombinaciones c
    LEFT JOIN BESTIAS_ALGORITMICAS.BI_Hecho_Pedidos p
        ON p.tiempo_id = c.tiempo_id
        AND p.sucursal_id = c.sucursal_id
        AND p.turno_venta_id = c.turno_venta_id
    GROUP BY
        c.tiempo_anio,
        c.tiempo_mes,
        c.sucursal_provincia,
        c.sucursal_localidad,
        c.turno_venta_hora;

GO

--------------------------------------------------------------------------- 5| Convercion de pedidos
CREATE VIEW BESTIAS_ALGORITMICAS.BI_Vista_ConversionPedidos AS
    WITH BaseCombinaciones AS (
    SELECT 
        t.tiempo_anio,
        t.tiempo_cuatrimestre,
        s.sucursal_id,
        e.estado_id,
        us.ubicacion_provincia as sucursal_provincia,
        us.ubicacion_localidad as sucursal_localidad,
        e.estado_tipo
    FROM (
        SELECT DISTINCT tiempo_anio, tiempo_cuatrimestre
        FROM BESTIAS_ALGORITMICAS.Bi_Dim_Tiempo
    ) t
    CROSS JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Sucursal s
    CROSS JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Estado e
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Ubicacion us 
        ON s.sucursal_ubicacion_id = us.ubicacion_id
    WHERE EXISTS (
        SELECT 1
        FROM BESTIAS_ALGORITMICAS.BI_Hecho_Pedidos p
        JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Tiempo tt ON p.tiempo_id = tt.tiempo_id
        WHERE tt.tiempo_anio = t.tiempo_anio
          AND tt.tiempo_cuatrimestre = t.tiempo_cuatrimestre
          AND p.sucursal_id = s.sucursal_id
    )
),
    PedidosPorEstado AS (
        SELECT
            t.tiempo_anio,
            t.tiempo_cuatrimestre,
            p.sucursal_id,
            p.estado_pedido_id,
            SUM(p.cantidad_pedidos) AS pedidos_estado
        FROM BESTIAS_ALGORITMICAS.BI_Hecho_Pedidos p
        JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Tiempo t
            ON p.tiempo_id = t.tiempo_id
        GROUP BY
            t.tiempo_anio,
            t.tiempo_cuatrimestre,
            p.sucursal_id,
            p.estado_pedido_id
    ),
    TotalPedidos AS (
        SELECT
            t.tiempo_anio,
            t.tiempo_cuatrimestre,
            p.sucursal_id,
            SUM(p.cantidad_pedidos) AS total_pedidos
        FROM BESTIAS_ALGORITMICAS.BI_Hecho_Pedidos p
        JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Tiempo t
            ON p.tiempo_id = t.tiempo_id
        GROUP BY
            t.tiempo_anio,
            t.tiempo_cuatrimestre,
            p.sucursal_id
    )
    SELECT
        bc.tiempo_anio,
        bc.tiempo_cuatrimestre,
        bc.sucursal_provincia,
        bc.sucursal_localidad,
        bc.estado_tipo,
        ROUND(100.0 * pedidos_estado / NULLIF(tp.total_pedidos, 0), 2) AS porcentaje_estado
    FROM BaseCombinaciones bc
    LEFT JOIN PedidosPorEstado pe
        ON pe.tiempo_anio = bc.tiempo_anio
       AND pe.tiempo_cuatrimestre = bc.tiempo_cuatrimestre
       AND pe.sucursal_id = bc.sucursal_id
       AND pe.estado_pedido_id = bc.estado_id
    LEFT JOIN TotalPedidos tp
        ON tp.tiempo_anio = bc.tiempo_anio
       AND tp.tiempo_cuatrimestre = bc.tiempo_cuatrimestre
       AND tp.sucursal_id = bc.sucursal_id;
GO

--------------------------------------------------------------------------- 6| Tiempo Promedio de Fabricacion
CREATE VIEW BESTIAS_ALGORITMICAS.BI_Vista_TiempoPromedioFabricacion AS
    SELECT
        t.tiempo_anio,
        t.tiempo_cuatrimestre,
        us.ubicacion_provincia as sucursal_provincia,
        us.ubicacion_localidad as sucursal_localidad,
        (SUM(f.total_dias_fabricacion)/SUM(f.cantidad_productos_vendidos)) AS tiempo_promedio_fabricacion
    FROM BESTIAS_ALGORITMICAS.BI_Hecho_Facturacion f
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Tiempo t
        ON f.tiempo_id = t.tiempo_id
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Sucursal s
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Ubicacion us 
        ON s.sucursal_ubicacion_id = us.ubicacion_id
        ON f.sucursal_id = s.sucursal_id
    GROUP BY
        t.tiempo_anio,
        t.tiempo_cuatrimestre,
        us.ubicacion_provincia,
        us.ubicacion_localidad;
GO

--------------------------------------------------------------------------- 7| Promedio de compras
CREATE VIEW BESTIAS_ALGORITMICAS.BI_Vista_PromedioComprasMensual AS
    SELECT
        t.tiempo_anio,
        t.tiempo_mes,
        ( SUM(c.monto_total_comprado) / SUM(c.cantidad_compras) ) AS promedio_compras
    FROM BESTIAS_ALGORITMICAS.BI_Hecho_Compras c
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Tiempo t
        ON c.tiempo_id = t.tiempo_id
    GROUP BY
        t.tiempo_anio,
        t.tiempo_mes;
GO

--------------------------------------------------------------------------- 8| Compra por tipo de material
CREATE VIEW BESTIAS_ALGORITMICAS.BI_Vista_ComprasPorTipoMaterial AS
    SELECT
        t.tiempo_anio,
        t.tiempo_cuatrimestre,
        us.ubicacion_provincia as sucursal_provincia,
        us.ubicacion_localidad as sucursal_localidad,
        m.material_tipo,
        SUM(c.monto_total_comprado) AS total_comprado
    FROM BESTIAS_ALGORITMICAS.BI_Hecho_Compras c
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Tiempo t
        ON c.tiempo_id = t.tiempo_id
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Sucursal s
        ON c.sucursal_id = s.sucursal_id
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Ubicacion us 
        ON s.sucursal_ubicacion_id = us.ubicacion_id
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Material m
        ON c.material_id = m.material_id
    GROUP BY
        t.tiempo_anio,
        t.tiempo_cuatrimestre,
        us.ubicacion_provincia,
        us.ubicacion_localidad,
        m.material_tipo;
GO

--------------------------------------------------------------------------- 9| Porcentaje de cumplimiento de envios
CREATE VIEW BESTIAS_ALGORITMICAS.BI_Vista_CumplimientoEnvios AS
    SELECT
        t.tiempo_anio,
        t.tiempo_mes,
        (100.0 * SUM(e.envios_a_tiempo) / NULLIF(SUM(e.total_envios), 0)) AS porcentaje_cumplimiento
    FROM BESTIAS_ALGORITMICAS.BI_Hecho_Envios e
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Tiempo t
        ON e.tiempo_id = t.tiempo_id
    GROUP BY
        t.tiempo_anio,
        t.tiempo_mes;
GO

--------------------------------------------------------------------------- 10| Localidades que pagan mayor costo de envio
CREATE VIEW BESTIAS_ALGORITMICAS.BI_Vista_LocalidadesMayorCostoEnvio AS
    SELECT TOP 3
        u.ubicacion_provincia,
        u.ubicacion_localidad,
        (SUM(e.monto_total_envios) / SUM(e.total_envios)) AS promedio_costo_envio
    FROM BESTIAS_ALGORITMICAS.BI_Hecho_Envios e
    JOIN BESTIAS_ALGORITMICAS.Bi_Dim_Ubicacion u
        ON e.ubicacion_destino_id = u.ubicacion_id
    GROUP BY u.ubicacion_provincia, u.ubicacion_localidad
    ORDER BY promedio_costo_envio DESC;
GO

-- Dimensiones
EXEC BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Tiempo
EXEC BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Turno_Venta
EXEC BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Material
EXEC BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Rango_Etario
EXEC BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Sillon_Modelo
EXEC BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Ubicacion
EXEC BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Estado
EXEC BESTIAS_ALGORITMICAS.migrar_Bi_Dim_Sucursal

--Hechos
EXEC BESTIAS_ALGORITMICAS.migrar_BI_Hecho_Compras
EXEC BESTIAS_ALGORITMICAS.migrar_Bi_Hecho_Envios
EXEC BESTIAS_ALGORITMICAS.migrar_Bi_Hecho_Pedido
EXEC BESTIAS_ALGORITMICAS.migrar_Bi_Hecho_Facturacion

PRINT 'Fin Migrando Datos.';
