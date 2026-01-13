USE GD1C2025
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.schemas WHERE name = 'BESTIAS_ALGORITMICAS'
)
BEGIN
    EXEC('CREATE SCHEMA BESTIAS_ALGORITMICAS');
END
GO

PRINT 'Creando tablas...'

/* Crear tabla Sucursal */
CREATE TABLE BESTIAS_ALGORITMICAS.Sucursal (
    sucursal_NroSucursal bigint PRIMARY KEY,
    sucursal_mail NVARCHAR (255),
    sucursal_telefono NVARCHAR (255),
    sucursal_provincia NVARCHAR (255),
    sucursal_localidad NVARCHAR (255),
    sucursal_direccion NVARCHAR (255)
);

/* Crear tabla Cliente */
CREATE TABLE BESTIAS_ALGORITMICAS.Cliente (
    cliente_dni bigint PRIMARY KEY,
    cliente_nombre NVARCHAR (255),
    cliente_apellido NVARCHAR (255),
    cliente_fechaNacimiento DATETIME2 (6),
    cliente_mail NVARCHAR (255),
    cliente_telefono NVARCHAR (255),
    cliente_provincia NVARCHAR (255),
    cliente_localidad NVARCHAR (255),
    cliente_direccion NVARCHAR (255)
);

/* Crear tabla Estado */
CREATE TABLE BESTIAS_ALGORITMICAS.Estado (
    estado_id bigint IDENTITY(1,1) PRIMARY KEY,
    estado_tipo NVARCHAR (255)
);

/* Crear tabla Pedido */
CREATE TABLE BESTIAS_ALGORITMICAS.Pedido (
    pedido_numero DECIMAL(18, 0) PRIMARY KEY,
    sucursal_NroSucursal bigint NOT NULL,
    cliente_dni bigint NOT NULL,
    estado_id bigint NOT NULL,
    pedido_fecha DATETIME2 (6),
    pedido_total DECIMAL(18, 2) 
	
	CONSTRAINT FK_Pedido_Sucursal FOREIGN KEY (sucursal_NroSucursal) 
		REFERENCES BESTIAS_ALGORITMICAS.Sucursal (sucursal_NroSucursal),
    
	CONSTRAINT FK_Pedido_Cliente FOREIGN KEY (cliente_dni)
		REFERENCES BESTIAS_ALGORITMICAS.Cliente (cliente_dni),
    
	CONSTRAINT FK_Pedido_Estado FOREIGN KEY (estado_id) 
		REFERENCES BESTIAS_ALGORITMICAS.Estado (estado_id)
);

/* Crear tabla Pedido_cancelacion */
CREATE TABLE BESTIAS_ALGORITMICAS.Pedido_Cancelacion (
    pedido_cancelacion_id bigint IDENTITY (1, 1) PRIMARY KEY,
    pedido_numero DECIMAL(18, 0) NOT NULL,
    pedido_cancelacion_motivo varchar(255),
    pedido_cancelacion_fecha DATETIME2 (6) 
	
	CONSTRAINT FK_Pedido_Cancelacion_Pedido FOREIGN KEY (pedido_numero) 
		REFERENCES BESTIAS_ALGORITMICAS.Pedido (pedido_numero)
);

/* --- TABLAS SOBRE COMPRA --- */

/* Crear tabla Proveedor */
CREATE TABLE BESTIAS_ALGORITMICAS.Proveedor (
    proveedor_cuit NVARCHAR (255) PRIMARY KEY,
    proveedor_razon_social NVARCHAR (255),
    proveedor_mail NVARCHAR (255),
    proveedor_telefono NVARCHAR (255),
    proveedor_provincia NVARCHAR (255),
    proveedor_localidad NVARCHAR (255),
    proveedor_direccion NVARCHAR (255)
);

/*TABLAS SOBRE SILLON*/

/* Crear tabla Medida */
CREATE TABLE BESTIAS_ALGORITMICAS.Medida (
    medida_id bigint IDENTITY (1, 1) PRIMARY KEY,
    medida_alto DECIMAL(18, 2),
    medida_ancho DECIMAL(18, 2),
    medida_profundidad DECIMAL(18, 2),
    medida_precio DECIMAL(18, 2)
);

/* Crear tabla Sillon_Modelo */
CREATE TABLE BESTIAS_ALGORITMICAS.Sillon_Modelo (
    sillon_modelo_codigo bigint PRIMARY KEY,
    sillon_modelo_nombre NVARCHAR (255),
    sillon_modelo_descripcion NVARCHAR (255),
    sillon_modelo_precio DECIMAL(18, 2)
);

/*Crear tabla Material_tipo*/
CREATE TABLE BESTIAS_ALGORITMICAS.Material_Tipo (
	material_tipo_id bigint PRIMARY KEY,
	material_tipo NVARCHAR(255)
);

/* Crear tabla Material */
CREATE TABLE BESTIAS_ALGORITMICAS.Material (
    material_id bigint IDENTITY (1, 1) PRIMARY KEY,
	material_tipo_id BIGINT,
    material_nombre NVARCHAR (255),
    material_precio DECIMAL(38, 2),
    material_descripcion NVARCHAR (255),

	CONSTRAINT FK_Material_Material_Tipo FOREIGN KEY (material_tipo_id) 
		REFERENCES BESTIAS_ALGORITMICAS.Material_Tipo (material_tipo_id)
);

/* Crear tabla Tela */
CREATE TABLE BESTIAS_ALGORITMICAS.Tela (
    material_id BIGINT PRIMARY KEY,
    tela_color NVARCHAR (255),
    tela_textura NVARCHAR (255),

    CONSTRAINT FK_Tela_Material FOREIGN KEY (material_id) 
		REFERENCES BESTIAS_ALGORITMICAS.Material (material_id)
);

/* Crear tabla Madera */
CREATE TABLE BESTIAS_ALGORITMICAS.Madera (
    material_id bigint PRIMARY KEY,
    madera_color NVARCHAR (255),
    madera_dureza NVARCHAR (255),

    CONSTRAINT FK_Madera_Material FOREIGN KEY (material_id) 
		REFERENCES BESTIAS_ALGORITMICAS.Material (material_id)
);

/* Crear tabla Relleno */
CREATE TABLE BESTIAS_ALGORITMICAS.Relleno (
    material_id bigint PRIMARY KEY,
    relleno_densidad DECIMAL(38, 2),

    CONSTRAINT FK_Relleno_Material FOREIGN KEY (material_id) 
		REFERENCES BESTIAS_ALGORITMICAS.Material (material_id)
);

/* Crear tabla Sillon */
CREATE TABLE BESTIAS_ALGORITMICAS.Sillon (
    sillon_codigo bigint PRIMARY KEY,
    material_id bigint NOT NULL,
    sillon_modelo_codigo bigint NOT NULL,
    medida_id bigint NOT NULL,

    CONSTRAINT FK_Sillon_Material FOREIGN KEY (material_id) 
		REFERENCES BESTIAS_ALGORITMICAS.Material (material_id),

    CONSTRAINT FK_Sillon_Sillon_Modelo FOREIGN KEY (sillon_modelo_codigo) 
		REFERENCES BESTIAS_ALGORITMICAS.Sillon_Modelo (sillon_modelo_codigo),

    CONSTRAINT FK_Sillon_Medida FOREIGN KEY (medida_id) 
		REFERENCES BESTIAS_ALGORITMICAS.Medida (medida_id)
);

/* Crear tabla Compra */
CREATE TABLE BESTIAS_ALGORITMICAS.Compra (
    compra_numero DECIMAL(18, 0) PRIMARY KEY,
    sucursal_NroSucursal bigint NOT NULL,
    proveedor_cuit NVARCHAR (255) NOT NULL,
    compra_fecha DATETIME2 (6),
    compra_total DECIMAL(18, 2) 
	
	CONSTRAINT FK_Compra_Sucursal FOREIGN KEY (sucursal_NroSucursal) 
		REFERENCES BESTIAS_ALGORITMICAS.Sucursal (sucursal_NroSucursal),

    CONSTRAINT FK_Compra_Proveedor FOREIGN KEY (proveedor_cuit) 
		REFERENCES BESTIAS_ALGORITMICAS.Proveedor (proveedor_cuit)
);

/* Crear tabla Factura */
CREATE TABLE BESTIAS_ALGORITMICAS.Factura (
    factura_numero bigint PRIMARY KEY,
    sucursal_NroSucursal bigint NOT NULL,
    cliente_dni bigint NOT NULL,
    factura_fecha DATETIME2 (6),
    factura_total DECIMAL(38, 2) 
	
	CONSTRAINT FK_Factura_Sucursal FOREIGN KEY (sucursal_NroSucursal) 
		REFERENCES BESTIAS_ALGORITMICAS.Sucursal (sucursal_NroSucursal),

    CONSTRAINT FK_Factura_Cliente FOREIGN KEY (cliente_dni)
		REFERENCES BESTIAS_ALGORITMICAS.Cliente (cliente_dni)
);

/* Crear tabla Envio */
CREATE TABLE BESTIAS_ALGORITMICAS.Envio (
    envio_numero bigint PRIMARY KEY,
    factura_numero bigint NOT NULL,
    envio_fecha_programada DATETIME2 (6),
    envio_fecha DATETIME2 (6),
    envio_importeTraslado DECIMAL(18, 2),
    envio_importeSubida DECIMAL(18, 2),
    envio_total DECIMAL(18, 2) 
	
	CONSTRAINT FK_Envio_Factura FOREIGN KEY (factura_numero) 
		REFERENCES BESTIAS_ALGORITMICAS.Factura (factura_numero)
);

/* TABLAS SOBRE DETALLES */

/* Crear tabla Detalle_Compra */
CREATE TABLE BESTIAS_ALGORITMICAS.Detalle_Compra (
    detalle_compra_numero bigint IDENTITY(1, 1) PRIMARY KEY,
    compra_numero decimal(18, 0) NOT NULL,
    material_id bigint NOT NULL,
    detalle_compra_cantidad DECIMAL(18, 0),
    detalle_compra_precio DECIMAL(18, 2),
    detalle_compra_subtotal DECIMAL(18, 2) 
	
	CONSTRAINT FK_Detalle_Compra_Compra FOREIGN KEY (compra_numero) 
		REFERENCES BESTIAS_ALGORITMICAS.Compra (compra_numero),

    CONSTRAINT FK_Detalle_Compra_Material FOREIGN KEY (material_id) 
		REFERENCES BESTIAS_ALGORITMICAS.Material (material_id)
);

/* Crear tabla Detalle_Pedido */
CREATE TABLE BESTIAS_ALGORITMICAS.Detalle_Pedido (
    detalle_pedido_id bigint IDENTITY(1, 1) PRIMARY KEY,
    sillon_codigo bigint NOT NULL,
    pedido_numero DECIMAL(18, 0) NOT NULL,
    detalle_pedido_cantidad bigint,
    detalle_pedido_precio DECIMAL(18, 2),
    detalle_pedido_subtotal DECIMAL(18, 2) 
	
	CONSTRAINT FK_Detalle_Pedido_Sillon FOREIGN KEY (sillon_codigo) 
		REFERENCES BESTIAS_ALGORITMICAS.Sillon (sillon_codigo),

    CONSTRAINT FK_Detalle_Pedido_Pedido FOREIGN KEY (pedido_numero) 
		REFERENCES BESTIAS_ALGORITMICAS.Pedido (pedido_numero)
);

/* Crear tabla Detalle_Factura */
CREATE TABLE BESTIAS_ALGORITMICAS.Detalle_Factura (
    detalle_factura_id bigint IDENTITY(1, 1) PRIMARY KEY,
    factura_numero bigint NOT NULL,
    detalle_pedido_id bigint NOT NULL,
    detalle_factura_cantidad DECIMAL(18, 0),
    detalle_factura_precio DECIMAL(18, 2),
    detalle_factura_subtotal DECIMAL(18, 2) 
	
	CONSTRAINT FK_Detalle_Factura_Factura FOREIGN KEY (factura_numero) 
		REFERENCES BESTIAS_ALGORITMICAS.Factura (factura_numero),

    CONSTRAINT FK_Detalle_Factura_Detalle_Pedido FOREIGN KEY (detalle_pedido_id) 
		REFERENCES BESTIAS_ALGORITMICAS.Detalle_Pedido (detalle_pedido_id)
);

PRINT 'Fin creacion tablas...'

PRINT 'Comenzando migracion de datos...'

/* |||-- MIGRACIÓN DE DATOS --|||*/
-- Migrar Sucursal
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Sucursal', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Sucursal;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Sucursal
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Sucursal (
        sucursal_NroSucursal, 
        sucursal_mail, 
        sucursal_telefono, 
        sucursal_provincia, 
        sucursal_localidad, 
        sucursal_direccion)
    SELECT DISTINCT
        Sucursal_NroSucursal,
        Sucursal_mail,
        Sucursal_telefono,
        Sucursal_Provincia,
        Sucursal_Localidad,
        Sucursal_Direccion
    FROM gd_esquema.Maestra
    WHERE Sucursal_NroSucursal IS NOT NULL;
END;
GO


-- Migrar Cliente
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Cliente', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Cliente;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Cliente
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Cliente (
        cliente_dni, 
        cliente_nombre, 
        cliente_apellido, 
        cliente_fechaNacimiento, 
        cliente_mail, 
        cliente_telefono, 
        cliente_provincia, 
        cliente_localidad, 
        cliente_direccion)
    SELECT DISTINCT
        Cliente_Dni,
        Cliente_Nombre,
        Cliente_Apellido,
        Cliente_FechaNacimiento,
        Cliente_Mail,
        Cliente_Telefono,
        Cliente_Provincia,
        Cliente_Localidad,
        Cliente_Direccion
    FROM gd_esquema.Maestra
    WHERE Cliente_Dni IS NOT NULL;
END;
GO


-- Migrar Estado
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Estado', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Estado;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Estado
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Estado (estado_tipo)
        SELECT DISTINCT Pedido_Estado
        FROM gd_esquema.Maestra
        WHERE Pedido_Estado IS NOT NULL;

END;
GO


-- Migrar Pedido
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Pedido', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Pedido;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Pedido
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Pedido (
        pedido_numero, 
        sucursal_NroSucursal, 
        cliente_dni, 
        estado_id, 
        pedido_fecha, 
        pedido_total)
    SELECT DISTINCT
        m.Pedido_Numero,
        m.Sucursal_NroSucursal,
        m.Cliente_Dni,
        e.estado_id,    -- e.estado_id será NULL si m.Pedido_Estado es NULL         
        m.Pedido_Fecha,
        m.Pedido_Total
    FROM gd_esquema.Maestra AS m
    LEFT JOIN BESTIAS_ALGORITMICAS.Estado AS e
        ON m.Pedido_Estado = e.estado_tipo
    WHERE m.Pedido_Numero IS NOT NULL;
END;
GO

-- Migrar Pedido_Cancelacion
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Pedido_Cancelacion', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Pedido_Cancelacion;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Pedido_Cancelacion
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Pedido_Cancelacion (
        pedido_numero, 
        pedido_cancelacion_motivo, 
        pedido_cancelacion_fecha)
    SELECT DISTINCT
        Pedido_Numero,
        Pedido_Cancelacion_Motivo,
        Pedido_Cancelacion_Fecha
    FROM gd_esquema.Maestra
    WHERE Pedido_Numero IS NOT NULL
      AND Pedido_Cancelacion_Fecha IS NOT NULL;
END;
GO


-- Migrar Proveedor
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Proveedor', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Proveedor;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Proveedor
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Proveedor (
        proveedor_cuit, 
        proveedor_razon_social, 
        proveedor_mail, 
        proveedor_telefono, 
        proveedor_provincia, 
        proveedor_localidad, 
        proveedor_direccion)
    SELECT DISTINCT
        Proveedor_Cuit,
        Proveedor_RazonSocial,
        Proveedor_Mail,
        Proveedor_Telefono,
        Proveedor_Provincia,
        Proveedor_Localidad,
        Proveedor_Direccion
    FROM gd_esquema.Maestra
    WHERE Proveedor_Cuit IS NOT NULL;
END;
GO


-- Migrar Medida
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Medida', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Medida;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Medida
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Medida (
        medida_alto,
        medida_ancho,
        medida_profundidad,
        medida_precio)
    SELECT DISTINCT
        Sillon_Medida_Alto,
        Sillon_Medida_Ancho,
        Sillon_Medida_Profundidad,
        Sillon_Medida_Precio
    FROM gd_esquema.Maestra
    WHERE Sillon_Medida_Alto IS NOT NULL
      AND Sillon_Medida_Ancho IS NOT NULL
      AND Sillon_Medida_Profundidad IS NOT NULL
      AND Material_Descripcion IS NOT NULL;
END;
GO


-- Migrar Sillon_Modelo
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Sillon_Modelo', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Sillon_Modelo;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Sillon_Modelo
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Sillon_Modelo (
        sillon_modelo_codigo, 
        sillon_modelo_nombre, 
        sillon_modelo_descripcion, 
        sillon_modelo_precio)
    SELECT DISTINCT
        Sillon_Modelo_Codigo,
        Sillon_Modelo,
        Sillon_Modelo_Descripcion,
        Sillon_Modelo_Precio
    FROM gd_esquema.Maestra
    WHERE Sillon_Modelo_Codigo IS NOT NULL;
END;
GO


-- Migrar Material_Tipo
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Material_Tipo', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Material_Tipo;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Material_Tipo
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Material_Tipo (
        material_tipo_id,
        material_tipo)
    VALUES 
        (1, 'Tela'),
        (2, 'Madera'),
        (3, 'Relleno');
END;
GO


-- Migrar Material
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Material', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Material;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Material
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Material (
        material_tipo_id,
        material_nombre,
        material_precio,
        material_descripcion)
    SELECT DISTINCT
        CASE Material_Tipo
            WHEN 'Tela' THEN 1
            WHEN 'Madera' THEN 2
            WHEN 'Relleno' THEN 3
        END AS material_tipo_id,
        Material_Nombre,
        Material_Precio,
        Material_Descripcion
    FROM gd_esquema.Maestra
    WHERE Material_Tipo IS NOT NULL
      AND Material_Nombre IS NOT NULL
      AND Material_Precio IS NOT NULL
      AND Material_Descripcion IS NOT NULL;
END;
GO


-- Migrar Tela
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Tela', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Tela;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Tela
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Tela (
        material_id, 
        tela_color, 
        tela_textura)
    SELECT DISTINCT
        mat.material_id, 
        maestra.Tela_Color, 
        maestra.Tela_Textura
    FROM gd_esquema.Maestra maestra
    JOIN BESTIAS_ALGORITMICAS.Material mat
        ON mat.material_nombre = maestra.Material_Nombre
        AND mat.material_precio = maestra.Material_Precio
        AND mat.material_descripcion = maestra.Material_Descripcion
    WHERE maestra.Material_Tipo = 'Tela';
END;
GO


-- Migrar Madera
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Madera', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Madera;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Madera
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Madera (
        material_id, 
        madera_color, 
        madera_dureza)
    SELECT DISTINCT
        mat.material_id,
        maestra.Madera_Color,
        maestra.Madera_Dureza
    FROM gd_esquema.Maestra maestra
    JOIN BESTIAS_ALGORITMICAS.Material mat
        ON mat.material_nombre = maestra.Material_Nombre
        AND mat.material_precio = maestra.Material_Precio
        AND mat.material_descripcion = maestra.Material_Descripcion
    WHERE maestra.Material_Tipo = 'Madera';
END;
GO


-- Migrar Relleno
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Relleno', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Relleno;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Relleno
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Relleno (
        material_id, 
        relleno_densidad)
    SELECT DISTINCT
        mat.material_id, 
        maestra.Relleno_Densidad
    FROM gd_esquema.Maestra maestra
    JOIN BESTIAS_ALGORITMICAS.Material mat
        ON mat.material_nombre = maestra.Material_Nombre
        AND mat.material_precio = maestra.Material_Precio
        AND mat.material_descripcion = maestra.Material_Descripcion
    WHERE maestra.Material_Tipo = 'Relleno';
END;
GO


-- Migrar Sillon
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Sillon', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Sillon;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Sillon
AS
BEGIN
    WITH DatosSillon AS (
        SELECT 
            maes.Sillon_Codigo,
            mat.material_id,
            maes.Sillon_Modelo_Codigo,
            med.medida_id,
            ROW_NUMBER() OVER (PARTITION BY maes.Sillon_Codigo ORDER BY mat.material_id, med.medida_id) AS rn
        FROM gd_esquema.Maestra maes
        JOIN BESTIAS_ALGORITMICAS.Material mat 
            ON maes.Material_Nombre = mat.material_nombre 
            AND maes.Material_Precio = mat.material_precio 
            AND maes.Material_Descripcion = mat.material_descripcion    
        JOIN BESTIAS_ALGORITMICAS.Medida med 
            ON maes.Sillon_Medida_Alto = med.medida_alto
            AND maes.Sillon_Medida_Ancho = med.medida_ancho 
            AND maes.Sillon_Medida_Profundidad = med.medida_profundidad 
            AND maes.Sillon_Medida_Precio = med.medida_precio
        WHERE maes.Sillon_Codigo IS NOT NULL
    )
    INSERT INTO BESTIAS_ALGORITMICAS.Sillon (
        sillon_codigo,
        material_id,
        sillon_modelo_codigo,
        medida_id
    )
    SELECT 
        sillon_codigo,
        material_id,
        sillon_modelo_codigo,
        medida_id
    FROM DatosSillon
    WHERE rn = 1
      AND NOT EXISTS (
          SELECT 1 
          FROM BESTIAS_ALGORITMICAS.Sillon s 
          WHERE s.sillon_codigo = DatosSillon.sillon_codigo
      );
END;
GO


-- Migrar Compra
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Compra', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Compra;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Compra
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Compra(
        compra_numero,
        sucursal_NroSucursal,
        proveedor_cuit,
        compra_fecha,
        compra_total)
    SELECT DISTINCT
        Compra_Numero,
        Sucursal_NroSucursal,
        Proveedor_Cuit,
        Compra_Fecha,
        Compra_Total
    FROM gd_esquema.Maestra
    WHERE Compra_Numero IS NOT NULL
      AND Sucursal_NroSucursal IS NOT NULL
      AND Proveedor_Cuit IS NOT NULL;
END;
GO


-- Migrar Factura
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Factura', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Factura;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Factura
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Factura(
        factura_numero,
        sucursal_NroSucursal,
        cliente_dni,
        factura_fecha,
        factura_total
    ) 
    SELECT DISTINCT
        Factura_Numero,
        Sucursal_NroSucursal,
        Cliente_Dni,
        Factura_Fecha,
        Factura_Total
    FROM gd_esquema.Maestra
    WHERE Factura_Numero IS NOT NULL
      AND Cliente_Dni IS NOT NULL
      AND Sucursal_NroSucursal IS NOT NULL;
END;
GO


-- Migrar Envio
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Envio', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Envio;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Envio
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Envio(
        envio_numero,
        factura_numero,
        envio_fecha_programada,
        envio_fecha,
        envio_importeTraslado,
        envio_importeSubida,
        envio_total)
    SELECT DISTINCT
        Envio_Numero,
        Factura_Numero,
        Envio_Fecha_Programada,
        Envio_Fecha,
        Envio_ImporteTraslado,
        Envio_importeSubida,
        Envio_Total
    FROM gd_esquema.Maestra
    WHERE Envio_Numero IS NOT NULL
      AND Factura_Numero IS NOT NULL;
END;
GO


-- Migrar Detalle_Compra
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Detalle_Compra', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Detalle_Compra;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Detalle_Compra
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Detalle_Compra(    
        compra_numero,
        material_id,
        detalle_compra_cantidad,
        detalle_compra_precio,
        detalle_compra_subtotal)
    SELECT DISTINCT
        m.Compra_Numero,
        mat.material_id,
        m.Detalle_Compra_Cantidad,
        m.Detalle_Compra_Precio,
        m.Detalle_Compra_SubTotal
    FROM gd_esquema.Maestra m
    JOIN BESTIAS_ALGORITMICAS.Material mat
        ON m.Material_Tipo IS NOT NULL
        AND m.Material_Nombre = mat.material_nombre
        AND m.Material_Precio = mat.material_precio
        AND m.Material_Descripcion = mat.material_descripcion
        AND (
            (m.Material_Tipo = 'Tela' AND mat.material_tipo_id = 1) OR
            (m.Material_Tipo = 'Madera' AND mat.material_tipo_id = 2) OR
            (m.Material_Tipo = 'Relleno' AND mat.material_tipo_id = 3)
        )
    WHERE 
        m.Compra_Numero IS NOT NULL
        AND m.Material_Tipo IS NOT NULL
        AND m.Material_Nombre IS NOT NULL
        AND m.Material_Precio IS NOT NULL
        AND m.Material_Descripcion IS NOT NULL
        AND m.Detalle_Compra_Cantidad IS NOT NULL
        AND m.Detalle_Compra_Precio IS NOT NULL
        AND m.Detalle_Compra_SubTotal IS NOT NULL;
END;
GO

-- Migrar Detalle_Pedido
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Detalle_Pedido', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Detalle_Pedido;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Detalle_Pedido
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Detalle_Pedido(
        sillon_codigo,
        pedido_numero,
        detalle_pedido_cantidad,
        detalle_pedido_precio,
        detalle_pedido_subtotal
    )
    SELECT DISTINCT
        Sillon_Codigo,
        Pedido_Numero,
        Detalle_Pedido_Cantidad,
        Detalle_Pedido_Precio,
        Detalle_Pedido_SubTotal
    FROM gd_esquema.Maestra
    WHERE
        Sillon_Codigo IS NOT NULL
        AND Pedido_Numero IS NOT NULL
        AND EXISTS (
            SELECT 1 FROM BESTIAS_ALGORITMICAS.Sillon s
            WHERE s.sillon_codigo = gd_esquema.Maestra.Sillon_Codigo
        );
END;
GO

-- Migrar Detalle_Factura
IF OBJECT_ID('BESTIAS_ALGORITMICAS.migrar_Detalle_Factura', 'P') IS NOT NULL
    DROP PROCEDURE BESTIAS_ALGORITMICAS.migrar_Detalle_Factura;
GO
CREATE PROCEDURE BESTIAS_ALGORITMICAS.migrar_Detalle_Factura
AS
BEGIN
    INSERT INTO BESTIAS_ALGORITMICAS.Detalle_Factura (
        factura_numero,
        detalle_pedido_id,
        detalle_factura_cantidad,
        detalle_factura_precio,
        detalle_factura_subtotal
    )
    SELECT DISTINCT
				m.Factura_Numero, 
				d.Detalle_Pedido_ID,
				m.Detalle_Factura_Cantidad, 
				m.Detalle_Factura_Precio, 
				m.Detalle_Factura_SubTotal
				FROM gd_esquema.Maestra m
				JOIN BESTIAS_ALGORITMICAS.Factura f ON m.factura_numero = f.factura_numero 
				                        AND m.Sucursal_NroSucursal = f.sucursal_NroSucursal
				JOIN BESTIAS_ALGORITMICAS.Detalle_Pedido d ON m.Pedido_Numero = d.pedido_numero
				                            AND d.detalle_pedido_cantidad = m.Detalle_Factura_Cantidad
				                            AND d.detalle_pedido_precio = m.Detalle_Factura_Precio
				                            AND d.detalle_pedido_subtotal = m.Detalle_Factura_SubTotal
				WHERE m.Factura_Numero IS NOT NULL 
				    AND d.Sillon_Codigo IS NOT NULL
				    AND m.Detalle_Factura_Cantidad IS NOT NULL
				    AND m.Detalle_Factura_Precio IS NOT NULL
				    AND m.Detalle_Factura_SubTotal IS NOT NULL
END;
GO

-- Ejecutar todos los procedimientos
EXEC BESTIAS_ALGORITMICAS.migrar_Sucursal;
EXEC BESTIAS_ALGORITMICAS.migrar_Cliente;
EXEC BESTIAS_ALGORITMICAS.migrar_Estado;
EXEC BESTIAS_ALGORITMICAS.migrar_Pedido;
EXEC BESTIAS_ALGORITMICAS.migrar_Pedido_Cancelacion;
EXEC BESTIAS_ALGORITMICAS.migrar_Proveedor;
EXEC BESTIAS_ALGORITMICAS.migrar_Medida;
EXEC BESTIAS_ALGORITMICAS.migrar_Sillon_Modelo;
EXEC BESTIAS_ALGORITMICAS.migrar_Material_Tipo;
EXEC BESTIAS_ALGORITMICAS.migrar_Material;
EXEC BESTIAS_ALGORITMICAS.migrar_Tela;
EXEC BESTIAS_ALGORITMICAS.migrar_Madera;
EXEC BESTIAS_ALGORITMICAS.migrar_Relleno;
EXEC BESTIAS_ALGORITMICAS.migrar_Sillon;
EXEC BESTIAS_ALGORITMICAS.migrar_Compra;
EXEC BESTIAS_ALGORITMICAS.migrar_Factura;
EXEC BESTIAS_ALGORITMICAS.migrar_Envio;
EXEC BESTIAS_ALGORITMICAS.migrar_Detalle_Compra;
EXEC BESTIAS_ALGORITMICAS.migrar_Detalle_Pedido;
EXEC BESTIAS_ALGORITMICAS.migrar_Detalle_Factura;
PRINT 'Fin migracion de datos...';
PRINT 'Migración ejecutada correctamente.';
