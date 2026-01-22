/* =========================================================
   1) SCHEMA
   ========================================================= */
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'Auth')
    EXEC('CREATE SCHEMA Auth');
GO

/* =========================================================
   2) Auth.Usuarios
   ========================================================= */
IF OBJECT_ID('Auth.Usuarios', 'U') IS NULL
BEGIN
    CREATE TABLE Auth.Usuarios
    (
        UsuarioId            INT IDENTITY(1,1) NOT NULL,
        UsuarioNombre        NVARCHAR(150)     NOT NULL,  -- (Id/Nombre con prefijo de entidad)

        -- Auditoría
        CreadoPor            INT              NOT NULL,
        FechaCreacion        DATETIME         NOT NULL CONSTRAINT DF_Auth_Usuarios_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor           INT              NULL,
        FechaEdicion         DATETIME         NULL,
        EliminadoPor         INT              NULL,
        FechaEliminacion     DATETIME         NULL,
        EsActivo             BIT              NOT NULL CONSTRAINT DF_Auth_Usuarios_EsActivo DEFAULT (1),

        CONSTRAINT PK_Auth_Usuarios PRIMARY KEY (UsuarioId)
    );

    CREATE UNIQUE INDEX UX_Auth_Usuarios_UsuarioNombre
        ON Auth.Usuarios (UsuarioNombre)
        WHERE EsActivo = 1;
END
GO

/* =========================================================
   3) Auth.Roles
   ========================================================= */
IF OBJECT_ID('Auth.Roles', 'U') IS NULL
BEGIN
    CREATE TABLE Auth.Roles
    (
        RolId                INT IDENTITY(1,1) NOT NULL,
        RolNombre            NVARCHAR(120)     NOT NULL, -- (Id/Nombre con prefijo de entidad)

        -- Auditoría
        UsuarioNombre        NVARCHAR(150)     NULL,
        CreadoPor            INT              NOT NULL,
        FechaCreacion        DATETIME         NOT NULL CONSTRAINT DF_Auth_Roles_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor           INT              NULL,
        FechaEdicion         DATETIME         NULL,
        EliminadoPor         INT              NULL,
        FechaEliminacion     DATETIME         NULL,
        EsActivo             BIT              NOT NULL CONSTRAINT DF_Auth_Roles_EsActivo DEFAULT (1),

        CONSTRAINT PK_Auth_Roles PRIMARY KEY (RolId)
    );

    CREATE UNIQUE INDEX UX_Auth_Roles_RolNombre
        ON Auth.Roles (RolNombre)
        WHERE EsActivo = 1;
END
GO

/* =========================================================
   4) Auth.Menus
   ========================================================= */
IF OBJECT_ID('Auth.Menus', 'U') IS NULL
BEGIN
    CREATE TABLE Auth.Menus
    (
        MenuId               INT IDENTITY(1,1) NOT NULL,
        MenuNombre           NVARCHAR(150)     NOT NULL, -- (Id/Nombre con prefijo de entidad)

        -- Campos funcionales (SIN prefijo, según tu regla)
        Ruta                 NVARCHAR(300)     NULL,
        Icono                NVARCHAR(100)     NULL,
        Orden                INT               NOT NULL CONSTRAINT DF_Auth_Menus_Orden DEFAULT (0),
        MenuPadreId          INT               NULL,

        -- Auditoría
        UsuarioNombre        NVARCHAR(150)     NULL,
        CreadoPor            INT              NOT NULL,
        FechaCreacion        DATETIME         NOT NULL CONSTRAINT DF_Auth_Menus_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor           INT              NULL,
        FechaEdicion         DATETIME         NULL,
        EliminadoPor         INT              NULL,
        FechaEliminacion     DATETIME         NULL,
        EsActivo             BIT              NOT NULL CONSTRAINT DF_Auth_Menus_EsActivo DEFAULT (1),

        CONSTRAINT PK_Auth_Menus PRIMARY KEY (MenuId),
        CONSTRAINT FK_Auth_Menus_MenuPadreId FOREIGN KEY (MenuPadreId) REFERENCES Auth.Menus(MenuId)
    );

    CREATE INDEX IX_Auth_Menus_MenuPadreId ON Auth.Menus (MenuPadreId);

    CREATE UNIQUE INDEX UX_Auth_Menus_Ruta
        ON Auth.Menus (Ruta)
        WHERE Ruta IS NOT NULL AND EsActivo = 1;
END
GO

/* =========================================================
   5) Auth.UsuariosRoles (tabla puente)
   ========================================================= */
IF OBJECT_ID('Auth.UsuariosRoles', 'U') IS NULL
BEGIN
    CREATE TABLE Auth.UsuariosRoles
    (
        UsuarioRolId         INT IDENTITY(1,1) NOT NULL,
        UsuarioRolNombre     NVARCHAR(150)     NULL, -- (Id/Nombre con prefijo de entidad)

        UsuarioId            INT               NOT NULL,
        RolId                INT               NOT NULL,

        -- Auditoría
        UsuarioNombre        NVARCHAR(150)     NULL,
        CreadoPor            INT              NOT NULL,
        FechaCreacion        DATETIME         NOT NULL CONSTRAINT DF_Auth_UsuariosRoles_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor           INT              NULL,
        FechaEdicion         DATETIME         NULL,
        EliminadoPor         INT              NULL,
        FechaEliminacion     DATETIME         NULL,
        EsActivo             BIT              NOT NULL CONSTRAINT DF_Auth_UsuariosRoles_EsActivo DEFAULT (1),

        CONSTRAINT PK_Auth_UsuariosRoles PRIMARY KEY (UsuarioRolId),
        CONSTRAINT FK_Auth_UsuariosRoles_UsuarioId FOREIGN KEY (UsuarioId) REFERENCES Auth.Usuarios(UsuarioId),
        CONSTRAINT FK_Auth_UsuariosRoles_RolId     FOREIGN KEY (RolId)     REFERENCES Auth.Roles(RolId)
    );

    CREATE UNIQUE INDEX UX_Auth_UsuariosRoles_UsuarioId_RolId_Activos
        ON Auth.UsuariosRoles (UsuarioId, RolId)
        WHERE EsActivo = 1;

    CREATE INDEX IX_Auth_UsuariosRoles_UsuarioId ON Auth.UsuariosRoles (UsuarioId);
    CREATE INDEX IX_Auth_UsuariosRoles_RolId     ON Auth.UsuariosRoles (RolId);
END
GO

/* =========================================================
   6) Auth.RolesMenus (tabla puente)
   ========================================================= */
IF OBJECT_ID('Auth.RolesMenus', 'U') IS NULL
BEGIN
    CREATE TABLE Auth.RolesMenus
    (
        RolMenuId            INT IDENTITY(1,1) NOT NULL,
        RolMenuNombre        NVARCHAR(150)     NULL, -- (Id/Nombre con prefijo de entidad)

        RolId                INT               NOT NULL,
        MenuId               INT               NOT NULL,

        -- Permisos por menú (SIN prefijo)
        PuedeVer             BIT NOT NULL CONSTRAINT DF_Auth_RolesMenus_PuedeVer DEFAULT (1),
        PuedeCrear           BIT NOT NULL CONSTRAINT DF_Auth_RolesMenus_PuedeCrear DEFAULT (0),
        PuedeEditar          BIT NOT NULL CONSTRAINT DF_Auth_RolesMenus_PuedeEditar DEFAULT (0),
        PuedeEliminar        BIT NOT NULL CONSTRAINT DF_Auth_RolesMenus_PuedeEliminar DEFAULT (0),

        -- Auditoría
        UsuarioNombre        NVARCHAR(150)     NULL,
        CreadoPor            INT              NOT NULL,
        FechaCreacion        DATETIME         NOT NULL CONSTRAINT DF_Auth_RolesMenus_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor           INT              NULL,
        FechaEdicion         DATETIME         NULL,
        EliminadoPor         INT              NULL,
        FechaEliminacion     DATETIME         NULL,
        EsActivo             BIT              NOT NULL CONSTRAINT DF_Auth_RolesMenus_EsActivo DEFAULT (1),

        CONSTRAINT PK_Auth_RolesMenus PRIMARY KEY (RolMenuId),
        CONSTRAINT FK_Auth_RolesMenus_RolId  FOREIGN KEY (RolId)  REFERENCES Auth.Roles(RolId),
        CONSTRAINT FK_Auth_RolesMenus_MenuId FOREIGN KEY (MenuId) REFERENCES Auth.Menus(MenuId)
    );

    CREATE UNIQUE INDEX UX_Auth_RolesMenus_RolId_MenuId_Activos
        ON Auth.RolesMenus (RolId, MenuId)
        WHERE EsActivo = 1;

    CREATE INDEX IX_Auth_RolesMenus_RolId  ON Auth.RolesMenus (RolId);
    CREATE INDEX IX_Auth_RolesMenus_MenuId ON Auth.RolesMenus (MenuId);
END
GO

/* =========================================================
   1) SCHEMA Core
   ========================================================= */
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'Core')
    EXEC('CREATE SCHEMA Core');
GO

/* =========================================================
   2) Core.Sucursales
   ========================================================= */
IF OBJECT_ID('Core.Sucursales', 'U') IS NULL
BEGIN
    CREATE TABLE Core.Sucursales
    (
        SucursalId           INT IDENTITY(1,1) NOT NULL,
        SucursalNombre       NVARCHAR(150)     NOT NULL,

        Codigo               NVARCHAR(50)      NULL,
        Direccion            NVARCHAR(250)     NULL,
        Telefono             NVARCHAR(50)      NULL,

        -- Auditoría
        UsuarioNombre        NVARCHAR(150)     NULL,
        CreadoPor            INT              NOT NULL,
        FechaCreacion        DATETIME         NOT NULL CONSTRAINT DF_Core_Sucursales_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor           INT              NULL,
        FechaEdicion         DATETIME         NULL,
        EliminadoPor         INT              NULL,
        FechaEliminacion     DATETIME         NULL,
        EsActivo             BIT              NOT NULL CONSTRAINT DF_Core_Sucursales_EsActivo DEFAULT (1),

        CONSTRAINT PK_Core_Sucursales PRIMARY KEY (SucursalId)
    );

    CREATE UNIQUE INDEX UX_Core_Sucursales_SucursalNombre
        ON Core.Sucursales (SucursalNombre)
        WHERE EsActivo = 1;

    CREATE UNIQUE INDEX UX_Core_Sucursales_Codigo
        ON Core.Sucursales (Codigo)
        WHERE Codigo IS NOT NULL AND EsActivo = 1;
END
GO

/* =========================================================
   3) Core.Almacenes
   ========================================================= */
IF OBJECT_ID('Core.Almacenes', 'U') IS NULL
BEGIN
    CREATE TABLE Core.Almacenes
    (
        AlmacenId            INT IDENTITY(1,1) NOT NULL,
        AlmacenNombre        NVARCHAR(150)     NOT NULL,

        SucursalId           INT               NOT NULL,
        Direccion            NVARCHAR(250)     NULL,

        -- Auditoría
        UsuarioNombre        NVARCHAR(150)     NULL,
        CreadoPor            INT              NOT NULL,
        FechaCreacion        DATETIME         NOT NULL CONSTRAINT DF_Core_Almacenes_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor           INT              NULL,
        FechaEdicion         DATETIME         NULL,
        EliminadoPor         INT              NULL,
        FechaEliminacion     DATETIME         NULL,
        EsActivo             BIT              NOT NULL CONSTRAINT DF_Core_Almacenes_EsActivo DEFAULT (1),

        CONSTRAINT PK_Core_Almacenes PRIMARY KEY (AlmacenId),
        CONSTRAINT FK_Core_Almacenes_SucursalId FOREIGN KEY (SucursalId) REFERENCES Core.Sucursales(SucursalId)
    );

    CREATE INDEX IX_Core_Almacenes_SucursalId ON Core.Almacenes (SucursalId);

    CREATE UNIQUE INDEX UX_Core_Almacenes_SucursalId_AlmacenNombre
        ON Core.Almacenes (SucursalId, AlmacenNombre)
        WHERE EsActivo = 1;
END
GO

/* =========================================================
   4) Core.UnidadesMedidas
   ========================================================= */
IF OBJECT_ID('Core.UnidadesMedidas', 'U') IS NULL
BEGIN
    CREATE TABLE Core.UnidadesMedidas
    (
        UnidadMedidaId       INT IDENTITY(1,1) NOT NULL,
        UnidadMedidaNombre   NVARCHAR(120)     NOT NULL,

        Abreviatura          NVARCHAR(20)      NULL,

        -- Auditoría
        UsuarioNombre        NVARCHAR(150)     NULL,
        CreadoPor            INT              NOT NULL,
        FechaCreacion        DATETIME         NOT NULL CONSTRAINT DF_Core_UnidadesMedidas_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor           INT              NULL,
        FechaEdicion         DATETIME         NULL,
        EliminadoPor         INT              NULL,
        FechaEliminacion     DATETIME         NULL,
        EsActivo             BIT              NOT NULL CONSTRAINT DF_Core_UnidadesMedidas_EsActivo DEFAULT (1),

        CONSTRAINT PK_Core_UnidadesMedidas PRIMARY KEY (UnidadMedidaId)
    );

    CREATE UNIQUE INDEX UX_Core_UnidadesMedidas_UnidadMedidaNombre
        ON Core.UnidadesMedidas (UnidadMedidaNombre)
        WHERE EsActivo = 1;

    CREATE UNIQUE INDEX UX_Core_UnidadesMedidas_Abreviatura
        ON Core.UnidadesMedidas (Abreviatura)
        WHERE Abreviatura IS NOT NULL AND EsActivo = 1;
END
GO

/* =========================================================
   5) Core.Marcas
   ========================================================= */
IF OBJECT_ID('Core.Marcas', 'U') IS NULL
BEGIN
    CREATE TABLE Core.Marcas
    (
        MarcaId              INT IDENTITY(1,1) NOT NULL,
        MarcaNombre          NVARCHAR(120)     NOT NULL,

        -- Auditoría
        UsuarioNombre        NVARCHAR(150)     NULL,
        CreadoPor            INT              NOT NULL,
        FechaCreacion        DATETIME         NOT NULL CONSTRAINT DF_Core_Marcas_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor           INT              NULL,
        FechaEdicion         DATETIME         NULL,
        EliminadoPor         INT              NULL,
        FechaEliminacion     DATETIME         NULL,
        EsActivo             BIT              NOT NULL CONSTRAINT DF_Core_Marcas_EsActivo DEFAULT (1),

        CONSTRAINT PK_Core_Marcas PRIMARY KEY (MarcaId)
    );

    CREATE UNIQUE INDEX UX_Core_Marcas_MarcaNombre
        ON Core.Marcas (MarcaNombre)
        WHERE EsActivo = 1;
END
GO

/* =========================================================
   6) Core.CategoriasProductos
   ========================================================= */
IF OBJECT_ID('Core.CategoriasProductos', 'U') IS NULL
BEGIN
    CREATE TABLE Core.CategoriasProductos
    (
        CategoriaProductoId       INT IDENTITY(1,1) NOT NULL,
        CategoriaProductoNombre   NVARCHAR(150)     NOT NULL,

        CategoriaPadreId          INT               NULL,

        -- Auditoría
        UsuarioNombre             NVARCHAR(150)     NULL,
        CreadoPor                 INT              NOT NULL,
        FechaCreacion             DATETIME         NOT NULL CONSTRAINT DF_Core_CategoriasProductos_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor                INT              NULL,
        FechaEdicion              DATETIME         NULL,
        EliminadoPor              INT              NULL,
        FechaEliminacion          DATETIME         NULL,
        EsActivo                  BIT              NOT NULL CONSTRAINT DF_Core_CategoriasProductos_EsActivo DEFAULT (1),

        CONSTRAINT PK_Core_CategoriasProductos PRIMARY KEY (CategoriaProductoId),
        CONSTRAINT FK_Core_CategoriasProductos_CategoriaPadreId FOREIGN KEY (CategoriaPadreId)
            REFERENCES Core.CategoriasProductos(CategoriaProductoId)
    );

    CREATE INDEX IX_Core_CategoriasProductos_CategoriaPadreId
        ON Core.CategoriasProductos (CategoriaPadreId);

    CREATE UNIQUE INDEX UX_Core_CategoriasProductos_CategoriaProductoNombre
        ON Core.CategoriasProductos (CategoriaProductoNombre)
        WHERE EsActivo = 1;
END
GO

/* =========================================================
   7) Core.Productos
   ========================================================= */
IF OBJECT_ID('Core.Productos', 'U') IS NULL
BEGIN
    CREATE TABLE Core.Productos
    (
        ProductoId           INT IDENTITY(1,1) NOT NULL,
        ProductoNombre       NVARCHAR(200)     NOT NULL,

        Codigo               NVARCHAR(80)      NULL,
        CategoriaProductoId  INT               NULL,
        MarcaId              INT               NULL,
        UnidadMedidaId       INT               NULL,

        Costo                DECIMAL(18,2)     NULL,
        TieneInventario      BIT               NOT NULL CONSTRAINT DF_Core_Productos_TieneInventario DEFAULT (1),

        -- Auditoría
        UsuarioNombre        NVARCHAR(150)     NULL,
        CreadoPor            INT              NOT NULL,
        FechaCreacion        DATETIME         NOT NULL CONSTRAINT DF_Core_Productos_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor           INT              NULL,
        FechaEdicion         DATETIME         NULL,
        EliminadoPor         INT              NULL,
        FechaEliminacion     DATETIME         NULL,
        EsActivo             BIT              NOT NULL CONSTRAINT DF_Core_Productos_EsActivo DEFAULT (1),

        CONSTRAINT PK_Core_Productos PRIMARY KEY (ProductoId),
        CONSTRAINT FK_Core_Productos_CategoriaProductoId FOREIGN KEY (CategoriaProductoId) REFERENCES Core.CategoriasProductos(CategoriaProductoId),
        CONSTRAINT FK_Core_Productos_MarcaId             FOREIGN KEY (MarcaId)             REFERENCES Core.Marcas(MarcaId),
        CONSTRAINT FK_Core_Productos_UnidadMedidaId      FOREIGN KEY (UnidadMedidaId)      REFERENCES Core.UnidadesMedidas(UnidadMedidaId)
    );

    CREATE INDEX IX_Core_Productos_CategoriaProductoId ON Core.Productos (CategoriaProductoId);
    CREATE INDEX IX_Core_Productos_MarcaId             ON Core.Productos (MarcaId);
    CREATE INDEX IX_Core_Productos_UnidadMedidaId      ON Core.Productos (UnidadMedidaId);

    CREATE UNIQUE INDEX UX_Core_Productos_Codigo
        ON Core.Productos (Codigo)
        WHERE Codigo IS NOT NULL AND EsActivo = 1;

    CREATE UNIQUE INDEX UX_Core_Productos_ProductoNombre
        ON Core.Productos (ProductoNombre)
        WHERE EsActivo = 1;
END
GO

/* =========================================================
   8) Core.ProductosUnidades
   ========================================================= */
IF OBJECT_ID('Core.ProductosUnidades', 'U') IS NULL
BEGIN
    CREATE TABLE Core.ProductosUnidades
    (
        ProductoUnidadId       INT IDENTITY(1,1) NOT NULL,
        ProductoUnidadNombre   NVARCHAR(150)     NULL, -- si no lo usas, puede quedar NULL

        ProductoId             INT               NOT NULL,
        UnidadMedidaId         INT               NOT NULL,
        Factor                 DECIMAL(18,6)     NOT NULL CONSTRAINT DF_Core_ProductosUnidades_Factor DEFAULT (1),

        -- Auditoría
        UsuarioNombre          NVARCHAR(150)     NULL,
        CreadoPor              INT              NOT NULL,
        FechaCreacion          DATETIME         NOT NULL CONSTRAINT DF_Core_ProductosUnidades_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor             INT              NULL,
        FechaEdicion           DATETIME         NULL,
        EliminadoPor           INT              NULL,
        FechaEliminacion       DATETIME         NULL,
        EsActivo               BIT              NOT NULL CONSTRAINT DF_Core_ProductosUnidades_EsActivo DEFAULT (1),

        CONSTRAINT PK_Core_ProductosUnidades PRIMARY KEY (ProductoUnidadId),
        CONSTRAINT FK_Core_ProductosUnidades_ProductoId     FOREIGN KEY (ProductoId)     REFERENCES Core.Productos(ProductoId),
        CONSTRAINT FK_Core_ProductosUnidades_UnidadMedidaId FOREIGN KEY (UnidadMedidaId) REFERENCES Core.UnidadesMedidas(UnidadMedidaId)
    );

    CREATE INDEX IX_Core_ProductosUnidades_ProductoId     ON Core.ProductosUnidades (ProductoId);
    CREATE INDEX IX_Core_ProductosUnidades_UnidadMedidaId ON Core.ProductosUnidades (UnidadMedidaId);

    CREATE UNIQUE INDEX UX_Core_ProductosUnidades_ProductoId_UnidadMedidaId
        ON Core.ProductosUnidades (ProductoId, UnidadMedidaId)
        WHERE EsActivo = 1;
END
GO

/* =========================================================
   9) Core.ListasPrecios
   ========================================================= */
IF OBJECT_ID('Core.ListasPrecios', 'U') IS NULL
BEGIN
    CREATE TABLE Core.ListasPrecios
    (
        ListaPrecioId        INT IDENTITY(1,1) NOT NULL,
        ListaPrecioNombre    NVARCHAR(150)     NOT NULL,

        EsPredeterminada     BIT               NOT NULL CONSTRAINT DF_Core_ListasPrecios_EsPredeterminada DEFAULT (0),
        VigenteDesde         DATE              NULL,
        VigenteHasta         DATE              NULL,

        -- Auditoría
        UsuarioNombre        NVARCHAR(150)     NULL,
        CreadoPor            INT              NOT NULL,
        FechaCreacion        DATETIME         NOT NULL CONSTRAINT DF_Core_ListasPrecios_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor           INT              NULL,
        FechaEdicion         DATETIME         NULL,
        EliminadoPor         INT              NULL,
        FechaEliminacion     DATETIME         NULL,
        EsActivo             BIT              NOT NULL CONSTRAINT DF_Core_ListasPrecios_EsActivo DEFAULT (1),

        CONSTRAINT PK_Core_ListasPrecios PRIMARY KEY (ListaPrecioId)
    );

    CREATE UNIQUE INDEX UX_Core_ListasPrecios_ListaPrecioNombre
        ON Core.ListasPrecios (ListaPrecioNombre)
        WHERE EsActivo = 1;
END
GO

/* =========================================================
   10) Core.PreciosProductos
   ========================================================= */
IF OBJECT_ID('Core.PreciosProductos', 'U') IS NULL
BEGIN
    CREATE TABLE Core.PreciosProductos
    (
        PrecioProductoId       INT IDENTITY(1,1) NOT NULL,
        PrecioProductoNombre   NVARCHAR(150)     NULL,

        ListaPrecioId          INT               NOT NULL,
        ProductoId             INT               NOT NULL,
        Precio                 DECIMAL(18,2)     NOT NULL,

        -- Auditoría
        UsuarioNombre          NVARCHAR(150)     NULL,
        CreadoPor              INT              NOT NULL,
        FechaCreacion          DATETIME         NOT NULL CONSTRAINT DF_Core_PreciosProductos_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor             INT              NULL,
        FechaEdicion           DATETIME         NULL,
        EliminadoPor           INT              NULL,
        FechaEliminacion       DATETIME         NULL,
        EsActivo               BIT              NOT NULL CONSTRAINT DF_Core_PreciosProductos_EsActivo DEFAULT (1),

        CONSTRAINT PK_Core_PreciosProductos PRIMARY KEY (PrecioProductoId),
        CONSTRAINT FK_Core_PreciosProductos_ListaPrecioId FOREIGN KEY (ListaPrecioId) REFERENCES Core.ListasPrecios(ListaPrecioId),
        CONSTRAINT FK_Core_PreciosProductos_ProductoId    FOREIGN KEY (ProductoId)    REFERENCES Core.Productos(ProductoId)
    );

    CREATE INDEX IX_Core_PreciosProductos_ListaPrecioId ON Core.PreciosProductos (ListaPrecioId);
    CREATE INDEX IX_Core_PreciosProductos_ProductoId    ON Core.PreciosProductos (ProductoId);

    CREATE UNIQUE INDEX UX_Core_PreciosProductos_ListaPrecioId_ProductoId
        ON Core.PreciosProductos (ListaPrecioId, ProductoId)
        WHERE EsActivo = 1;
END
GO

/* =========================================================
   11) Core.MetodosPagos
   ========================================================= */
IF OBJECT_ID('Core.MetodosPagos', 'U') IS NULL
BEGIN
    CREATE TABLE Core.MetodosPagos
    (
        MetodoPagoId         INT IDENTITY(1,1) NOT NULL,
        MetodoPagoNombre     NVARCHAR(120)     NOT NULL,

        -- Auditoría
        UsuarioNombre        NVARCHAR(150)     NULL,
        CreadoPor            INT              NOT NULL,
        FechaCreacion        DATETIME         NOT NULL CONSTRAINT DF_Core_MetodosPagos_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor           INT              NULL,
        FechaEdicion         DATETIME         NULL,
        EliminadoPor         INT              NULL,
        FechaEliminacion     DATETIME         NULL,
        EsActivo             BIT              NOT NULL CONSTRAINT DF_Core_MetodosPagos_EsActivo DEFAULT (1),

        CONSTRAINT PK_Core_Metodos

/* =========================================================
   1) SCHEMA Crm
   ========================================================= */
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'Crm')
    EXEC('CREATE SCHEMA Crm');
GO

/* =========================================================
   2) Crm.Clientes
   ========================================================= */
IF OBJECT_ID('Crm.Clientes', 'U') IS NULL
BEGIN
    CREATE TABLE Crm.Clientes
    (
        ClienteId            INT IDENTITY(1,1) NOT NULL,
        ClienteNombre        NVARCHAR(200)     NOT NULL,

        Documento            NVARCHAR(50)      NULL,  -- RNC/Cédula/Pasaporte
        Email                NVARCHAR(320)     NULL,
        Telefono             NVARCHAR(50)      NULL,

        -- Auditoría
        UsuarioNombre        NVARCHAR(150)     NULL,
        CreadoPor            INT              NOT NULL,
        FechaCreacion        DATETIME         NOT NULL CONSTRAINT DF_Crm_Clientes_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor           INT              NULL,
        FechaEdicion         DATETIME         NULL,
        EliminadoPor         INT              NULL,
        FechaEliminacion     DATETIME         NULL,
        EsActivo             BIT              NOT NULL CONSTRAINT DF_Crm_Clientes_EsActivo DEFAULT (1),

        CONSTRAINT PK_Crm_Clientes PRIMARY KEY (ClienteId)
    );

    CREATE UNIQUE INDEX UX_Crm_Clientes_Documento
        ON Crm.Clientes (Documento)
        WHERE Documento IS NOT NULL AND EsActivo = 1;

    CREATE UNIQUE INDEX UX_Crm_Clientes_Email
        ON Crm.Clientes (Email)
        WHERE Email IS NOT NULL AND EsActivo = 1;

    CREATE INDEX IX_Crm_Clientes_ClienteNombre
        ON Crm.Clientes (ClienteNombre);
END
GO

/* =========================================================
   3) Crm.DireccionesClientes
   ========================================================= */
IF OBJECT_ID('Crm.DireccionesClientes', 'U') IS NULL
BEGIN
    CREATE TABLE Crm.DireccionesClientes
    (
        DireccionClienteId       INT IDENTITY(1,1) NOT NULL,
        DireccionClienteNombre   NVARCHAR(150)     NULL, -- etiqueta: Casa/Trabajo/etc.

        ClienteId                INT               NOT NULL,
        Direccion                NVARCHAR(300)     NOT NULL,
        Ciudad                   NVARCHAR(120)     NULL,
        Provincia                NVARCHAR(120)     NULL,
        Pais                     NVARCHAR(120)     NULL,
        EsPrincipal              BIT               NOT NULL CONSTRAINT DF_Crm_DireccionesClientes_EsPrincipal DEFAULT (0),

        -- Auditoría
        UsuarioNombre            NVARCHAR(150)     NULL,
        CreadoPor                INT              NOT NULL,
        FechaCreacion            DATETIME         NOT NULL CONSTRAINT DF_Crm_DireccionesClientes_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor               INT              NULL,
        FechaEdicion             DATETIME         NULL,
        EliminadoPor             INT              NULL,
        FechaEliminacion         DATETIME         NULL,
        EsActivo                 BIT              NOT NULL CONSTRAINT DF_Crm_DireccionesClientes_EsActivo DEFAULT (1),

        CONSTRAINT PK_Crm_DireccionesClientes PRIMARY KEY (DireccionClienteId),
        CONSTRAINT FK_Crm_DireccionesClientes_ClienteId FOREIGN KEY (ClienteId) REFERENCES Crm.Clientes(ClienteId)
    );

    CREATE INDEX IX_Crm_DireccionesClientes_ClienteId
        ON Crm.DireccionesClientes (ClienteId);

    -- Solo una dirección principal activa por cliente
    CREATE UNIQUE INDEX UX_Crm_DireccionesClientes_PrincipalPorCliente
        ON Crm.DireccionesClientes (ClienteId)
        WHERE EsPrincipal = 1 AND EsActivo = 1;
END
GO

/* =========================================================
   4) Crm.ContactosClientes
   ========================================================= */
IF OBJECT_ID('Crm.ContactosClientes', 'U') IS NULL
BEGIN
    CREATE TABLE Crm.ContactosClientes
    (
        ContactoClienteId       INT IDENTITY(1,1) NOT NULL,
        ContactoClienteNombre   NVARCHAR(200)     NOT NULL, -- nombre del contacto

        ClienteId               INT               NOT NULL,
        Cargo                   NVARCHAR(120)     NULL,
        Email                   NVARCHAR(320)     NULL,
        Telefono                NVARCHAR(50)      NULL,
        EsPrincipal             BIT               NOT NULL CONSTRAINT DF_Crm_ContactosClientes_EsPrincipal DEFAULT (0),

        -- Auditoría
        UsuarioNombre           NVARCHAR(150)     NULL,
        CreadoPor               INT              NOT NULL,
        FechaCreacion           DATETIME         NOT NULL CONSTRAINT DF_Crm_ContactosClientes_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor              INT              NULL,
        FechaEdicion            DATETIME         NULL,
        EliminadoPor            INT              NULL,
        FechaEliminacion        DATETIME         NULL,
        EsActivo                BIT              NOT NULL CONSTRAINT DF_Crm_ContactosClientes_EsActivo DEFAULT (1),

        CONSTRAINT PK_Crm_ContactosClientes PRIMARY KEY (ContactoClienteId),
        CONSTRAINT FK_Crm_ContactosClientes_ClienteId FOREIGN KEY (ClienteId) REFERENCES Crm.Clientes(ClienteId)
    );

    CREATE INDEX IX_Crm_ContactosClientes_ClienteId
        ON Crm.ContactosClientes (ClienteId);

    CREATE UNIQUE INDEX UX_Crm_ContactosClientes_PrincipalPorCliente
        ON Crm.ContactosClientes (ClienteId)
        WHERE EsPrincipal = 1 AND EsActivo = 1;
END
GO

/* =========================================================
   1) SCHEMA Purchasing
   ========================================================= */
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'Purchasing')
    EXEC('CREATE SCHEMA Purchasing');
GO

/* =========================================================
   2) Purchasing.Proveedores
   ========================================================= */
IF OBJECT_ID('Purchasing.Proveedores', 'U') IS NULL
BEGIN
    CREATE TABLE Purchasing.Proveedores
    (
        ProveedorId         INT IDENTITY(1,1) NOT NULL,
        ProveedorNombre     NVARCHAR(200)     NOT NULL,

        Documento           NVARCHAR(50)      NULL,  -- RNC/Cédula
        Email               NVARCHAR(320)     NULL,
        Telefono            NVARCHAR(50)      NULL,
        Direccion           NVARCHAR(300)     NULL,

        -- Auditoría
        UsuarioNombre       NVARCHAR(150)     NULL,
        CreadoPor           INT              NOT NULL,
        FechaCreacion       DATETIME         NOT NULL CONSTRAINT DF_Purchasing_Proveedores_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor          INT              NULL,
        FechaEdicion        DATETIME         NULL,
        EliminadoPor        INT              NULL,
        FechaEliminacion    DATETIME         NULL,
        EsActivo            BIT              NOT NULL CONSTRAINT DF_Purchasing_Proveedores_EsActivo DEFAULT (1),

        CONSTRAINT PK_Purchasing_Proveedores PRIMARY KEY (ProveedorId)
    );

    CREATE UNIQUE INDEX UX_Purchasing_Proveedores_Documento
        ON Purchasing.Proveedores (Documento)
        WHERE Documento IS NOT NULL AND EsActivo = 1;

    CREATE UNIQUE INDEX UX_Purchasing_Proveedores_Email
        ON Purchasing.Proveedores (Email)
        WHERE Email IS NOT NULL AND EsActivo = 1;

    CREATE INDEX IX_Purchasing_Proveedores_ProveedorNombre
        ON Purchasing.Proveedores (ProveedorNombre);
END
GO

/* =========================================================
   3) Purchasing.Compras
   ========================================================= */
IF OBJECT_ID('Purchasing.Compras', 'U') IS NULL
BEGIN
    CREATE TABLE Purchasing.Compras
    (
        CompraId            INT IDENTITY(1,1) NOT NULL,
        CompraNombre        NVARCHAR(150)     NULL, -- etiqueta opcional

        ProveedorId         INT              NOT NULL,
        SucursalId          INT              NOT NULL,
        AlmacenId           INT              NOT NULL,

        Fecha               DATETIME         NOT NULL CONSTRAINT DF_Purchasing_Compras_Fecha DEFAULT (GETDATE()),
        NumeroDocumento     NVARCHAR(80)      NULL,  -- No. factura proveedor
        Comentario          NVARCHAR(300)     NULL,

        Subtotal            DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Purchasing_Compras_Subtotal DEFAULT (0),
        Descuento           DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Purchasing_Compras_Descuento DEFAULT (0),
        Impuesto            DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Purchasing_Compras_Impuesto DEFAULT (0),
        Total               DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Purchasing_Compras_Total DEFAULT (0),

        Estado              NVARCHAR(30)      NOT NULL CONSTRAINT DF_Purchasing_Compras_Estado DEFAULT ('Borrador'), -- Borrador/Confirmada/Anulada

        -- Auditoría
        UsuarioNombre       NVARCHAR(150)     NULL,
        CreadoPor           INT              NOT NULL,
        FechaCreacion       DATETIME         NOT NULL CONSTRAINT DF_Purchasing_Compras_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor          INT              NULL,
        FechaEdicion        DATETIME         NULL,
        EliminadoPor        INT              NULL,
        FechaEliminacion    DATETIME         NULL,
        EsActivo            BIT              NOT NULL CONSTRAINT DF_Purchasing_Compras_EsActivo DEFAULT (1),

        CONSTRAINT PK_Purchasing_Compras PRIMARY KEY (CompraId),
        CONSTRAINT FK_Purchasing_Compras_ProveedorId FOREIGN KEY (ProveedorId) REFERENCES Purchasing.Proveedores(ProveedorId),
        CONSTRAINT FK_Purchasing_Compras_SucursalId  FOREIGN KEY (SucursalId)  REFERENCES Core.Sucursales(SucursalId),
        CONSTRAINT FK_Purchasing_Compras_AlmacenId   FOREIGN KEY (AlmacenId)   REFERENCES Core.Almacenes(AlmacenId)
    );

    CREATE INDEX IX_Purchasing_Compras_ProveedorId ON Purchasing.Compras (ProveedorId);
    CREATE INDEX IX_Purchasing_Compras_SucursalId  ON Purchasing.Compras (SucursalId);
    CREATE INDEX IX_Purchasing_Compras_AlmacenId   ON Purchasing.Compras (AlmacenId);
    CREATE INDEX IX_Purchasing_Compras_Fecha       ON Purchasing.Compras (Fecha);

    CREATE UNIQUE INDEX UX_Purchasing_Compras_NumeroDocumento
        ON Purchasing.Compras (ProveedorId, NumeroDocumento)
        WHERE NumeroDocumento IS NOT NULL AND EsActivo = 1;
END
GO

/* =========================================================
   4) Purchasing.ComprasDetalles
   ========================================================= */
IF OBJECT_ID('Purchasing.ComprasDetalles', 'U') IS NULL
BEGIN
    CREATE TABLE Purchasing.ComprasDetalles
    (
        CompraDetalleId         INT IDENTITY(1,1) NOT NULL,
        CompraDetalleNombre     NVARCHAR(150)     NULL,

        CompraId                INT              NOT NULL,
        ProductoId              INT              NOT NULL,

        Cantidad                DECIMAL(18,4)    NOT NULL CONSTRAINT DF_Purchasing_ComprasDetalles_Cantidad DEFAULT (0),
        Costo                   DECIMAL(18,2)    NOT NULL CONSTRAINT DF_Purchasing_ComprasDetalles_Costo DEFAULT (0),
        Descuento               DECIMAL(18,2)    NOT NULL CONSTRAINT DF_Purchasing_ComprasDetalles_Descuento DEFAULT (0),
        Impuesto                DECIMAL(18,2)    NOT NULL CONSTRAINT DF_Purchasing_ComprasDetalles_Impuesto DEFAULT (0),
        Total                   DECIMAL(18,2)    NOT NULL CONSTRAINT DF_Purchasing_ComprasDetalles_Total DEFAULT (0),

        -- Auditoría
        UsuarioNombre           NVARCHAR(150)    NULL,
        CreadoPor               INT             NOT NULL,
        FechaCreacion           DATETIME        NOT NULL CONSTRAINT DF_Purchasing_ComprasDetalles_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor              INT             NULL,
        FechaEdicion            DATETIME        NULL,
        EliminadoPor            INT             NULL,
        FechaEliminacion        DATETIME        NULL,
        EsActivo                BIT             NOT NULL CONSTRAINT DF_Purchasing_ComprasDetalles_EsActivo DEFAULT (1),

        CONSTRAINT PK_Purchasing_ComprasDetalles PRIMARY KEY (CompraDetalleId),
        CONSTRAINT FK_Purchasing_ComprasDetalles_CompraId   FOREIGN KEY (CompraId)   REFERENCES Purchasing.Compras(CompraId),
        CONSTRAINT FK_Purchasing_ComprasDetalles_ProductoId FOREIGN KEY (ProductoId) REFERENCES Core.Productos(ProductoId)
    );

    CREATE INDEX IX_Purchasing_ComprasDetalles_CompraId   ON Purchasing.ComprasDetalles (CompraId);
    CREATE INDEX IX_Purchasing_ComprasDetalles_ProductoId ON Purchasing.ComprasDetalles (ProductoId);
END
GO

/* =========================================================
   5) Purchasing.RecepcionesCompras
   ========================================================= */
IF OBJECT_ID('Purchasing.RecepcionesCompras', 'U') IS NULL
BEGIN
    CREATE TABLE Purchasing.RecepcionesCompras
    (
        RecepcionCompraId       INT IDENTITY(1,1) NOT NULL,
        RecepcionCompraNombre   NVARCHAR(150)     NULL,

        CompraId                INT              NOT NULL,
        Fecha                   DATETIME         NOT NULL CONSTRAINT DF_Purchasing_RecepcionesCompras_Fecha DEFAULT (GETDATE()),
        Comentario              NVARCHAR(300)     NULL,
        Estado                  NVARCHAR(30)      NOT NULL CONSTRAINT DF_Purchasing_RecepcionesCompras_Estado DEFAULT ('Confirmada'),

        -- Auditoría
        UsuarioNombre           NVARCHAR(150)     NULL,
        CreadoPor               INT              NOT NULL,
        FechaCreacion           DATETIME         NOT NULL CONSTRAINT DF_Purchasing_RecepcionesCompras_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor              INT              NULL,
        FechaEdicion            DATETIME         NULL,
        EliminadoPor            INT              NULL,
        FechaEliminacion        DATETIME         NULL,
        EsActivo                BIT              NOT NULL CONSTRAINT DF_Purchasing_RecepcionesCompras_EsActivo DEFAULT (1),

        CONSTRAINT PK_Purchasing_RecepcionesCompras PRIMARY KEY (RecepcionCompraId),
        CONSTRAINT FK_Purchasing_RecepcionesCompras_CompraId FOREIGN KEY (CompraId) REFERENCES Purchasing.Compras(CompraId)
    );

    CREATE INDEX IX_Purchasing_RecepcionesCompras_CompraId ON Purchasing.RecepcionesCompras (CompraId);
    CREATE INDEX IX_Purchasing_RecepcionesCompras_Fecha    ON Purchasing.RecepcionesCompras (Fecha);
END
GO

/* =========================================================
   6) Purchasing.RecepcionesComprasDetalles
   ========================================================= */
IF OBJECT_ID('Purchasing.RecepcionesComprasDetalles', 'U') IS NULL
BEGIN
    CREATE TABLE Purchasing.RecepcionesComprasDetalles
    (
        RecepcionCompraDetalleId       INT IDENTITY(1,1) NOT NULL,
        RecepcionCompraDetalleNombre   NVARCHAR(150)     NULL,

        RecepcionCompraId              INT              NOT NULL,
        ProductoId                     INT              NOT NULL,

        Cantidad                       DECIMAL(18,4)    NOT NULL CONSTRAINT DF_Purchasing_RecepcionesComprasDetalles_Cantidad DEFAULT (0),

        -- Auditoría
        UsuarioNombre                  NVARCHAR(150)     NULL,
        CreadoPor                      INT              NOT NULL,
        FechaCreacion                  DATETIME         NOT NULL CONSTRAINT DF_Purchasing_RecepcionesComprasDetalles_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor                     INT              NULL,
        FechaEdicion                   DATETIME         NULL,
        EliminadoPor                   INT              NULL,
        FechaEliminacion               DATETIME         NULL,
        EsActivo                       BIT              NOT NULL CONSTRAINT DF_Purchasing_RecepcionesComprasDetalles_EsActivo DEFAULT (1),

        CONSTRAINT PK_Purchasing_RecepcionesComprasDetalles PRIMARY KEY (RecepcionCompraDetalleId),
        CONSTRAINT FK_Purchasing_RecepcionesComprasDetalles_RecepcionCompraId FOREIGN KEY (RecepcionCompraId) REFERENCES Purchasing.RecepcionesCompras(RecepcionCompraId),
        CONSTRAINT FK_Purchasing_RecepcionesComprasDetalles_ProductoId         FOREIGN KEY (ProductoId)        REFERENCES Core.Productos(ProductoId)
    );

    CREATE INDEX IX_Purchasing_RecepcionesComprasDetalles_RecepcionCompraId ON Purchasing.RecepcionesComprasDetalles (RecepcionCompraId);
    CREATE INDEX IX_Purchasing_RecepcionesComprasDetalles_ProductoId        ON Purchasing.RecepcionesComprasDetalles (ProductoId);
END
GO

/* =========================================================
   7) Purchasing.DevolucionesCompras
   ========================================================= */
IF OBJECT_ID('Purchasing.DevolucionesCompras', 'U') IS NULL
BEGIN
    CREATE TABLE Purchasing.DevolucionesCompras
    (
        DevolucionCompraId      INT IDENTITY(1,1) NOT NULL,
        DevolucionCompraNombre  NVARCHAR(150)     NULL,

        CompraId                INT              NOT NULL,
        Fecha                   DATETIME         NOT NULL CONSTRAINT DF_Purchasing_DevolucionesCompras_Fecha DEFAULT (GETDATE()),
        Comentario              NVARCHAR(300)     NULL,
        Estado                  NVARCHAR(30)      NOT NULL CONSTRAINT DF_Purchasing_DevolucionesCompras_Estado DEFAULT ('Confirmada'),

        -- Auditoría
        UsuarioNombre           NVARCHAR(150)     NULL,
        CreadoPor               INT              NOT NULL,
        FechaCreacion           DATETIME         NOT NULL CONSTRAINT DF_Purchasing_DevolucionesCompras_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor              INT              NULL,
        FechaEdicion            DATETIME         NULL,
        EliminadoPor            INT              NULL,
        FechaEliminacion        DATETIME         NULL,
        EsActivo                BIT              NOT NULL CONSTRAINT DF_Purchasing_DevolucionesCompras_EsActivo DEFAULT (1),

        CONSTRAINT PK_Purchasing_DevolucionesCompras PRIMARY KEY (DevolucionCompraId),
        CONSTRAINT FK_Purchasing_DevolucionesCompras_CompraId FOREIGN KEY (CompraId) REFERENCES Purchasing.Compras(CompraId)
    );

    CREATE INDEX IX_Purchasing_DevolucionesCompras_CompraId ON Purchasing.DevolucionesCompras (CompraId);
    CREATE INDEX IX_Purchasing_DevolucionesCompras_Fecha    ON Purchasing.DevolucionesCompras (Fecha);
END
GO

/* =========================================================
   8) Purchasing.DevolucionesComprasDetalles
   ========================================================= */
IF OBJECT_ID('Purchasing.DevolucionesComprasDetalles', 'U') IS NULL
BEGIN
    CREATE TABLE Purchasing.DevolucionesComprasDetalles
    (
        DevolucionCompraDetalleId      INT IDENTITY(1,1) NOT NULL,
        DevolucionCompraDetalleNombre  NVARCHAR(150)     NULL,

        DevolucionCompraId             INT              NOT NULL,
        ProductoId                     INT              NOT NULL,
        Cantidad                       DECIMAL(18,4)    NOT NULL CONSTRAINT DF_Purchasing_DevolucionesComprasDetalles_Cantidad DEFAULT (0),

        -- Auditoría
        UsuarioNombre                  NVARCHAR(150)     NULL,
        CreadoPor                      INT              NOT NULL,
        FechaCreacion                  DATETIME         NOT NULL CONSTRAINT DF_Purchasing_DevolucionesComprasDetalles_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor                     INT              NULL,
        FechaEdicion                   DATETIME         NULL,
        EliminadoPor                   INT              NULL,
        FechaEliminacion               DATETIME         NULL,
        EsActivo                       BIT              NOT NULL CONSTRAINT DF_Purchasing_DevolucionesComprasDetalles_EsActivo DEFAULT (1),

        CONSTRAINT PK_Purchasing_DevolucionesComprasDetalles PRIMARY KEY (DevolucionCompraDetalleId),
        CONSTRAINT FK_Purchasing_DevolucionesComprasDetalles_DevolucionCompraId FOREIGN KEY (DevolucionCompraId) REFERENCES Purchasing.DevolucionesCompras(DevolucionCompraId),
        CONSTRAINT FK_Purchasing_DevolucionesComprasDetalles_ProductoId          FOREIGN KEY (ProductoId)         REFERENCES Core.Productos(ProductoId)
    );

    CREATE INDEX IX_Purchasing_DevolucionesComprasDetalles_DevolucionCompraId ON Purchasing.DevolucionesComprasDetalles (DevolucionCompraId);
    CREATE INDEX IX_Purchasing_DevolucionesComprasDetalles_ProductoId         ON Purchasing.DevolucionesComprasDetalles (ProductoId);
END
GO

/* =========================================================
   9) Purchasing.PagosProveedores
   ========================================================= */
IF OBJECT_ID('Purchasing.PagosProveedores', 'U') IS NULL
BEGIN
    CREATE TABLE Purchasing.PagosProveedores
    (
        PagoProveedorId        INT IDENTITY(1,1) NOT NULL,
        PagoProveedorNombre    NVARCHAR(150)     NULL,

        ProveedorId            INT              NOT NULL,
        SucursalId             INT              NOT NULL,
        Fecha                  DATETIME         NOT NULL CONSTRAINT DF_Purchasing_PagosProveedores_Fecha DEFAULT (GETDATE()),
        Comentario             NVARCHAR(300)     NULL,
        Total                  DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Purchasing_PagosProveedores_Total DEFAULT (0),

        -- Auditoría
        UsuarioNombre          NVARCHAR(150)     NULL,
        CreadoPor              INT              NOT NULL,
        FechaCreacion          DATETIME         NOT NULL CONSTRAINT DF_Purchasing_PagosProveedores_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor             INT              NULL,
        FechaEdicion           DATETIME         NULL,
        EliminadoPor           INT              NULL,
        FechaEliminacion       DATETIME         NULL,
        EsActivo               BIT              NOT NULL CONSTRAINT DF_Purchasing_PagosProveedores_EsActivo DEFAULT (1),

        CONSTRAINT PK_Purchasing_PagosProveedores PRIMARY KEY (PagoProveedorId),
        CONSTRAINT FK_Purchasing_PagosProveedores_ProveedorId FOREIGN KEY (ProveedorId) REFERENCES Purchasing.Proveedores(ProveedorId),
        CONSTRAINT FK_Purchasing_PagosProveedores_SucursalId  FOREIGN KEY (SucursalId)  REFERENCES Core.Sucursales(SucursalId)
    );

    CREATE INDEX IX_Purchasing_PagosProveedores_ProveedorId ON Purchasing.PagosProveedores (ProveedorId);
    CREATE INDEX IX_Purchasing_PagosProveedores_SucursalId  ON Purchasing.PagosProveedores (SucursalId);
    CREATE INDEX IX_Purchasing_PagosProveedores_Fecha       ON Purchasing.PagosProveedores (Fecha);
END
GO

/* =========================================================
   10) Purchasing.PagosProveedoresDetalles
   ========================================================= */
IF OBJECT_ID('Purchasing.PagosProveedoresDetalles', 'U') IS NULL
BEGIN
    CREATE TABLE Purchasing.PagosProveedoresDetalles
    (
        PagoProveedorDetalleId       INT IDENTITY(1,1) NOT NULL,
        PagoProveedorDetalleNombre   NVARCHAR(150)     NULL,

        PagoProveedorId              INT              NOT NULL,
        MetodoPagoId                 INT              NOT NULL,
        Monto                        DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Purchasing_PagosProveedoresDetalles_Monto DEFAULT (0),
        Referencia                   NVARCHAR(120)     NULL,

        -- Auditoría
        UsuarioNombre                NVARCHAR(150)     NULL,
        CreadoPor                    INT              NOT NULL,
        FechaCreacion                DATETIME         NOT NULL CONSTRAINT DF_Purchasing_PagosProveedoresDetalles_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor                   INT              NULL,
        FechaEdicion                 DATETIME         NULL,
        EliminadoPor                 INT              NULL,
        FechaEliminacion             DATETIME         NULL,
        EsActivo                     BIT              NOT NULL CONSTRAINT DF_Purchasing_PagosProveedoresDetalles_EsActivo DEFAULT (1),

        CONSTRAINT PK_Purchasing_PagosProveedoresDetalles PRIMARY KEY (PagoProveedorDetalleId),
        CONSTRAINT FK_Purchasing_PagosProveedoresDetalles_PagoProveedorId FOREIGN KEY (PagoProveedorId) REFERENCES Purchasing.PagosProveedores(PagoProveedorId),
        CONSTRAINT FK_Purchasing_PagosProveedoresDetalles_MetodoPagoId    FOREIGN KEY (MetodoPagoId)    REFERENCES Core.MetodosPagos(MetodoPagoId)
    );

    CREATE INDEX IX_Purchasing_PagosProveedoresDetalles_PagoProveedorId ON Purchasing.PagosProveedoresDetalles (PagoProveedorId);
    CREATE INDEX IX_Purchasing_PagosProveedoresDetalles_MetodoPagoId    ON Purchasing.PagosProveedoresDetalles (MetodoPagoId);
END
GO

/* =========================================================
   11) Purchasing.ComprasComprobantes
   ========================================================= */
IF OBJECT_ID('Purchasing.ComprasComprobantes', 'U') IS NULL
BEGIN
    CREATE TABLE Purchasing.ComprasComprobantes
    (
        CompraComprobanteId      INT IDENTITY(1,1) NOT NULL,
        CompraComprobanteNombre  NVARCHAR(150)     NULL,

        CompraId                 INT              NOT NULL,
        Tipo                     NVARCHAR(30)      NULL, -- Ej: Factura, NCF, etc.
        Numero                   NVARCHAR(80)      NOT NULL,
        Fecha                    DATETIME         NOT NULL CONSTRAINT DF_Purchasing_ComprasComprobantes_Fecha DEFAULT (GETDATE()),

        -- Auditoría
        UsuarioNombre            NVARCHAR(150)     NULL,
        CreadoPor                INT              NOT NULL,
        FechaCreacion            DATETIME         NOT NULL CONSTRAINT DF_Purchasing_ComprasComprobantes_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor               INT              NULL,
        FechaEdicion             DATETIME         NULL,
        EliminadoPor             INT              NULL,
        FechaEliminacion         DATETIME         NULL,
        EsActivo                 BIT              NOT NULL CONSTRAINT DF_Purchasing_ComprasComprobantes_EsActivo DEFAULT (1),

        CONSTRAINT PK_Purchasing_ComprasComprobantes PRIMARY KEY (CompraComprobanteId),
        CONSTRAINT FK_Purchasing_ComprasComprobantes_CompraId FOREIGN KEY (CompraId) REFERENCES Purchasing.Compras(CompraId)
    );

    CREATE INDEX IX_Purchasing_ComprasComprobantes_CompraId ON Purchasing.ComprasComprobantes (CompraId);

    CREATE UNIQUE INDEX UX_Purchasing_ComprasComprobantes_Numero
        ON Purchasing.ComprasComprobantes (Numero)
        WHERE EsActivo = 1;
END
GO
/* =========================================================
   1) SCHEMA Inventory
   ========================================================= */
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'Inventory')
    EXEC('CREATE SCHEMA Inventory');
GO

/* =========================================================
   2) Inventory.Existencias
   ========================================================= */
IF OBJECT_ID('Inventory.Existencias', 'U') IS NULL
BEGIN
    CREATE TABLE Inventory.Existencias
    (
        ExistenciaId         INT IDENTITY(1,1) NOT NULL,
        ExistenciaNombre     NVARCHAR(150)     NULL,

        AlmacenId            INT              NOT NULL,
        ProductoId           INT              NOT NULL,
        Cantidad             DECIMAL(18,4)     NOT NULL CONSTRAINT DF_Inventory_Existencias_Cantidad DEFAULT (0),

        -- Auditoría
        UsuarioNombre        NVARCHAR(150)     NULL,
        CreadoPor            INT              NOT NULL,
        FechaCreacion        DATETIME         NOT NULL CONSTRAINT DF_Inventory_Existencias_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor           INT              NULL,
        FechaEdicion         DATETIME         NULL,
        EliminadoPor         INT              NULL,
        FechaEliminacion     DATETIME         NULL,
        EsActivo             BIT              NOT NULL CONSTRAINT DF_Inventory_Existencias_EsActivo DEFAULT (1),

        CONSTRAINT PK_Inventory_Existencias PRIMARY KEY (ExistenciaId),
        CONSTRAINT FK_Inventory_Existencias_AlmacenId  FOREIGN KEY (AlmacenId)  REFERENCES Core.Almacenes(AlmacenId),
        CONSTRAINT FK_Inventory_Existencias_ProductoId FOREIGN KEY (ProductoId) REFERENCES Core.Productos(ProductoId)
    );

    CREATE UNIQUE INDEX UX_Inventory_Existencias_AlmacenId_ProductoId
        ON Inventory.Existencias (AlmacenId, ProductoId)
        WHERE EsActivo = 1;

    CREATE INDEX IX_Inventory_Existencias_ProductoId ON Inventory.Existencias (ProductoId);
END
GO

/* =========================================================
   3) Inventory.MovimientosInventarios
   ========================================================= */
IF OBJECT_ID('Inventory.MovimientosInventarios', 'U') IS NULL
BEGIN
    CREATE TABLE Inventory.MovimientosInventarios
    (
        MovimientoInventarioId       INT IDENTITY(1,1) NOT NULL,
        MovimientoInventarioNombre   NVARCHAR(150)     NULL,

        Fecha                        DATETIME          NOT NULL CONSTRAINT DF_Inventory_MovimientosInventarios_Fecha DEFAULT (GETDATE()),
        Tipo                         NVARCHAR(30)      NOT NULL, -- Entrada/Salida/Transferencia/Ajuste
        Referencia                   NVARCHAR(80)      NULL,     -- No. doc o referencia externa
        Origen                       NVARCHAR(30)      NULL,     -- Compra/Venta/DevolucionCompra/DevolucionVenta/Ajuste/etc.

        AlmacenId                    INT               NOT NULL,
        ProductoId                   INT               NOT NULL,
        Cantidad                     DECIMAL(18,4)     NOT NULL, -- positiva entrada, negativa salida (o usar Tipo)
        CostoUnitario                DECIMAL(18,2)     NULL,

        -- Campos de enlace opcionales (sin FKs estrictas para no amarrar demasiado)
        CompraId                     INT               NULL,
        VentaId                      INT               NULL,
        AjusteInventarioId           INT               NULL,
        TransferenciaInventarioId    INT               NULL,

        Comentario                   NVARCHAR(300)     NULL,

        -- Auditoría
        UsuarioNombre                NVARCHAR(150)     NULL,
        CreadoPor                    INT              NOT NULL,
        FechaCreacion                DATETIME         NOT NULL CONSTRAINT DF_Inventory_MovimientosInventarios_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor                   INT              NULL,
        FechaEdicion                 DATETIME         NULL,
        EliminadoPor                 INT              NULL,
        FechaEliminacion             DATETIME         NULL,
        EsActivo                     BIT              NOT NULL CONSTRAINT DF_Inventory_MovimientosInventarios_EsActivo DEFAULT (1),

        CONSTRAINT PK_Inventory_MovimientosInventarios PRIMARY KEY (MovimientoInventarioId),
        CONSTRAINT FK_Inventory_MovimientosInventarios_AlmacenId  FOREIGN KEY (AlmacenId)  REFERENCES Core.Almacenes(AlmacenId),
        CONSTRAINT FK_Inventory_MovimientosInventarios_ProductoId FOREIGN KEY (ProductoId) REFERENCES Core.Productos(ProductoId)
    );

    CREATE INDEX IX_Inventory_MovimientosInventarios_Fecha     ON Inventory.MovimientosInventarios (Fecha);
    CREATE INDEX IX_Inventory_MovimientosInventarios_AlmacenId ON Inventory.MovimientosInventarios (AlmacenId);
    CREATE INDEX IX_Inventory_MovimientosInventarios_ProductoId ON Inventory.MovimientosInventarios (ProductoId);
    CREATE INDEX IX_Inventory_MovimientosInventarios_Tipo      ON Inventory.MovimientosInventarios (Tipo);
END
GO

/* =========================================================
   4) Inventory.AjustesInventarios
   ========================================================= */
IF OBJECT_ID('Inventory.AjustesInventarios', 'U') IS NULL
BEGIN
    CREATE TABLE Inventory.AjustesInventarios
    (
        AjusteInventarioId      INT IDENTITY(1,1) NOT NULL,
        AjusteInventarioNombre  NVARCHAR(150)     NULL,

        Fecha                   DATETIME         NOT NULL CONSTRAINT DF_Inventory_AjustesInventarios_Fecha DEFAULT (GETDATE()),
        AlmacenId               INT              NOT NULL,
        Motivo                  NVARCHAR(200)     NULL,
        Comentario              NVARCHAR(300)     NULL,
        Estado                  NVARCHAR(30)      NOT NULL CONSTRAINT DF_Inventory_AjustesInventarios_Estado DEFAULT ('Confirmado'),

        -- Auditoría
        UsuarioNombre           NVARCHAR(150)     NULL,
        CreadoPor               INT              NOT NULL,
        FechaCreacion           DATETIME         NOT NULL CONSTRAINT DF_Inventory_AjustesInventarios_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor              INT              NULL,
        FechaEdicion            DATETIME         NULL,
        EliminadoPor            INT              NULL,
        FechaEliminacion        DATETIME         NULL,
        EsActivo                BIT              NOT NULL CONSTRAINT DF_Inventory_AjustesInventarios_EsActivo DEFAULT (1),

        CONSTRAINT PK_Inventory_AjustesInventarios PRIMARY KEY (AjusteInventarioId),
        CONSTRAINT FK_Inventory_AjustesInventarios_AlmacenId FOREIGN KEY (AlmacenId) REFERENCES Core.Almacenes(AlmacenId)
    );

    CREATE INDEX IX_Inventory_AjustesInventarios_AlmacenId ON Inventory.AjustesInventarios (AlmacenId);
    CREATE INDEX IX_Inventory_AjustesInventarios_Fecha     ON Inventory.AjustesInventarios (Fecha);
END
GO

/* =========================================================
   5) Inventory.AjustesInventariosDetalles
   ========================================================= */
IF OBJECT_ID('Inventory.AjustesInventariosDetalles', 'U') IS NULL
BEGIN
    CREATE TABLE Inventory.AjustesInventariosDetalles
    (
        AjusteInventarioDetalleId      INT IDENTITY(1,1) NOT NULL,
        AjusteInventarioDetalleNombre  NVARCHAR(150)     NULL,

        AjusteInventarioId             INT              NOT NULL,
        ProductoId                     INT              NOT NULL,

        CantidadAntes                  DECIMAL(18,4)     NULL,
        CantidadDespues                DECIMAL(18,4)     NOT NULL,
        Diferencia                     AS (ISNULL(CantidadDespues,0) - ISNULL(CantidadAntes,0)) PERSISTED,

        CostoUnitario                  DECIMAL(18,2)     NULL,

        -- Auditoría
        UsuarioNombre                  NVARCHAR(150)     NULL,
        CreadoPor                      INT              NOT NULL,
        FechaCreacion                  DATETIME         NOT NULL CONSTRAINT DF_Inventory_AjustesInventariosDetalles_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor                     INT              NULL,
        FechaEdicion                   DATETIME         NULL,
        EliminadoPor                   INT              NULL,
        FechaEliminacion               DATETIME         NULL,
        EsActivo                       BIT              NOT NULL CONSTRAINT DF_Inventory_AjustesInventariosDetalles_EsActivo DEFAULT (1),

        CONSTRAINT PK_Inventory_AjustesInventariosDetalles PRIMARY KEY (AjusteInventarioDetalleId),
        CONSTRAINT FK_Inventory_AjustesInventariosDetalles_AjusteInventarioId FOREIGN KEY (AjusteInventarioId) REFERENCES Inventory.AjustesInventarios(AjusteInventarioId),
        CONSTRAINT FK_Inventory_AjustesInventariosDetalles_ProductoId         FOREIGN KEY (ProductoId)        REFERENCES Core.Productos(ProductoId)
    );

    CREATE INDEX IX_Inventory_AjustesInventariosDetalles_AjusteInventarioId ON Inventory.AjustesInventariosDetalles (AjusteInventarioId);
    CREATE INDEX IX_Inventory_AjustesInventariosDetalles_ProductoId         ON Inventory.AjustesInventariosDetalles (ProductoId);
END
GO

/* =========================================================
   6) Inventory.TransferenciasInventarios
   ========================================================= */
IF OBJECT_ID('Inventory.TransferenciasInventarios', 'U') IS NULL
BEGIN
    CREATE TABLE Inventory.TransferenciasInventarios
    (
        TransferenciaInventarioId      INT IDENTITY(1,1) NOT NULL,
        TransferenciaInventarioNombre  NVARCHAR(150)     NULL,

        Fecha                          DATETIME         NOT NULL CONSTRAINT DF_Inventory_TransferenciasInventarios_Fecha DEFAULT (GETDATE()),
        AlmacenOrigenId                INT              NOT NULL,
        AlmacenDestinoId               INT              NOT NULL,
        Comentario                     NVARCHAR(300)     NULL,
        Estado                         NVARCHAR(30)      NOT NULL CONSTRAINT DF_Inventory_TransferenciasInventarios_Estado DEFAULT ('Confirmada'),

        -- Auditoría
        UsuarioNombre                  NVARCHAR(150)     NULL,
        CreadoPor                      INT              NOT NULL,
        FechaCreacion                  DATETIME         NOT NULL CONSTRAINT DF_Inventory_TransferenciasInventarios_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor                     INT              NULL,
        FechaEdicion                   DATETIME         NULL,
        EliminadoPor                   INT              NULL,
        FechaEliminacion               DATETIME         NULL,
        EsActivo                       BIT              NOT NULL CONSTRAINT DF_Inventory_TransferenciasInventarios_EsActivo DEFAULT (1),

        CONSTRAINT PK_Inventory_TransferenciasInventarios PRIMARY KEY (TransferenciaInventarioId),
        CONSTRAINT FK_Inventory_TransferenciasInventarios_AlmacenOrigenId  FOREIGN KEY (AlmacenOrigenId)  REFERENCES Core.Almacenes(AlmacenId),
        CONSTRAINT FK_Inventory_TransferenciasInventarios_AlmacenDestinoId FOREIGN KEY (AlmacenDestinoId) REFERENCES Core.Almacenes(AlmacenId)
    );

    CREATE INDEX IX_Inventory_TransferenciasInventarios_AlmacenOrigenId  ON Inventory.TransferenciasInventarios (AlmacenOrigenId);
    CREATE INDEX IX_Inventory_TransferenciasInventarios_AlmacenDestinoId ON Inventory.TransferenciasInventarios (AlmacenDestinoId);
    CREATE INDEX IX_Inventory_TransferenciasInventarios_Fecha            ON Inventory.TransferenciasInventarios (Fecha);
END
GO

/* =========================================================
   7) Inventory.TransferenciasInventariosDetalles
   ========================================================= */
IF OBJECT_ID('Inventory.TransferenciasInventariosDetalles', 'U') IS NULL
BEGIN
    CREATE TABLE Inventory.TransferenciasInventariosDetalles
    (
        TransferenciaInventarioDetalleId      INT IDENTITY(1,1) NOT NULL,
        TransferenciaInventarioDetalleNombre  NVARCHAR(150)     NULL,

        TransferenciaInventarioId             INT              NOT NULL,
        ProductoId                            INT              NOT NULL,
        Cantidad                              DECIMAL(18,4)     NOT NULL CONSTRAINT DF_Inventory_TransferenciasInventariosDetalles_Cantidad DEFAULT (0),

        -- Auditoría
        UsuarioNombre                         NVARCHAR(150)     NULL,
        CreadoPor                             INT              NOT NULL,
        FechaCreacion                         DATETIME         NOT NULL CONSTRAINT DF_Inventory_TransferenciasInventariosDetalles_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor                            INT              NULL,
        FechaEdicion                          DATETIME         NULL,
        EliminadoPor                          INT              NULL,
        FechaEliminacion                      DATETIME         NULL,
        EsActivo                              BIT              NOT NULL CONSTRAINT DF_Inventory_TransferenciasInventariosDetalles_EsActivo DEFAULT (1),

        CONSTRAINT PK_Inventory_TransferenciasInventariosDetalles PRIMARY KEY (TransferenciaInventarioDetalleId),
        CONSTRAINT FK_Inventory_TransferenciasInventariosDetalles_TransferenciaInventarioId FOREIGN KEY (TransferenciaInventarioId) REFERENCES Inventory.TransferenciasInventarios(TransferenciaInventarioId),
        CONSTRAINT FK_Inventory_TransferenciasInventariosDetalles_ProductoId                FOREIGN KEY (ProductoId)                REFERENCES Core.Productos(ProductoId)
    );

    CREATE INDEX IX_Inventory_TransferenciasInventariosDetalles_TransferenciaInventarioId ON Inventory.TransferenciasInventariosDetalles (TransferenciaInventarioId);
    CREATE INDEX IX_Inventory_TransferenciasInventariosDetalles_ProductoId                ON Inventory.TransferenciasInventariosDetalles (ProductoId);
END
GO

/* =========================================================
   1) SCHEMA Sales
   ========================================================= */
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'Sales')
    EXEC('CREATE SCHEMA Sales');
GO

/* =========================================================
   2) Sales.Ventas
   ========================================================= */
IF OBJECT_ID('Sales.Ventas', 'U') IS NULL
BEGIN
    CREATE TABLE Sales.Ventas
    (
        VentaId             INT IDENTITY(1,1) NOT NULL,
        VentaNombre         NVARCHAR(150)     NULL,

        ClienteId           INT              NOT NULL,
        SucursalId          INT              NOT NULL,
        AlmacenId           INT              NOT NULL,

        Fecha               DATETIME         NOT NULL CONSTRAINT DF_Sales_Ventas_Fecha DEFAULT (GETDATE()),
        NumeroDocumento     NVARCHAR(80)      NULL, -- No. interno / comprobante externo si aplica
        Comentario          NVARCHAR(300)     NULL,

        Subtotal            DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Sales_Ventas_Subtotal DEFAULT (0),
        Descuento           DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Sales_Ventas_Descuento DEFAULT (0),
        Impuesto            DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Sales_Ventas_Impuesto DEFAULT (0),
        Total               DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Sales_Ventas_Total DEFAULT (0),

        Estado              NVARCHAR(30)      NOT NULL CONSTRAINT DF_Sales_Ventas_Estado DEFAULT ('Borrador'), -- Borrador/Confirmada/Anulada

        -- Auditoría
        UsuarioNombre       NVARCHAR(150)     NULL,
        CreadoPor           INT              NOT NULL,
        FechaCreacion       DATETIME         NOT NULL CONSTRAINT DF_Sales_Ventas_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor          INT              NULL,
        FechaEdicion        DATETIME         NULL,
        EliminadoPor        INT              NULL,
        FechaEliminacion    DATETIME         NULL,
        EsActivo            BIT              NOT NULL CONSTRAINT DF_Sales_Ventas_EsActivo DEFAULT (1),

        CONSTRAINT PK_Sales_Ventas PRIMARY KEY (VentaId),
        CONSTRAINT FK_Sales_Ventas_ClienteId  FOREIGN KEY (ClienteId)  REFERENCES Crm.Clientes(ClienteId),
        CONSTRAINT FK_Sales_Ventas_SucursalId FOREIGN KEY (SucursalId) REFERENCES Core.Sucursales(SucursalId),
        CONSTRAINT FK_Sales_Ventas_AlmacenId  FOREIGN KEY (AlmacenId)  REFERENCES Core.Almacenes(AlmacenId)
    );

    CREATE INDEX IX_Sales_Ventas_ClienteId  ON Sales.Ventas (ClienteId);
    CREATE INDEX IX_Sales_Ventas_SucursalId ON Sales.Ventas (SucursalId);
    CREATE INDEX IX_Sales_Ventas_AlmacenId  ON Sales.Ventas (AlmacenId);
    CREATE INDEX IX_Sales_Ventas_Fecha      ON Sales.Ventas (Fecha);

    CREATE UNIQUE INDEX UX_Sales_Ventas_NumeroDocumento
        ON Sales.Ventas (SucursalId, NumeroDocumento)
        WHERE NumeroDocumento IS NOT NULL AND EsActivo = 1;
END
GO

/* =========================================================
   3) Sales.VentasDetalles
   ========================================================= */
IF OBJECT_ID('Sales.VentasDetalles', 'U') IS NULL
BEGIN
    CREATE TABLE Sales.VentasDetalles
    (
        VentaDetalleId         INT IDENTITY(1,1) NOT NULL,
        VentaDetalleNombre     NVARCHAR(150)     NULL,

        VentaId                INT              NOT NULL,
        ProductoId             INT              NOT NULL,

        Cantidad               DECIMAL(18,4)    NOT NULL CONSTRAINT DF_Sales_VentasDetalles_Cantidad DEFAULT (0),
        Precio                 DECIMAL(18,2)    NOT NULL CONSTRAINT DF_Sales_VentasDetalles_Precio DEFAULT (0),
        Descuento              DECIMAL(18,2)    NOT NULL CONSTRAINT DF_Sales_VentasDetalles_Descuento DEFAULT (0),
        Impuesto               DECIMAL(18,2)    NOT NULL CONSTRAINT DF_Sales_VentasDetalles_Impuesto DEFAULT (0),
        Total                  DECIMAL(18,2)    NOT NULL CONSTRAINT DF_Sales_VentasDetalles_Total DEFAULT (0),

        -- Auditoría
        UsuarioNombre          NVARCHAR(150)    NULL,
        CreadoPor              INT             NOT NULL,
        FechaCreacion          DATETIME        NOT NULL CONSTRAINT DF_Sales_VentasDetalles_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor             INT             NULL,
        FechaEdicion           DATETIME        NULL,
        EliminadoPor           INT             NULL,
        FechaEliminacion       DATETIME        NULL,
        EsActivo               BIT             NOT NULL CONSTRAINT DF_Sales_VentasDetalles_EsActivo DEFAULT (1),

        CONSTRAINT PK_Sales_VentasDetalles PRIMARY KEY (VentaDetalleId),
        CONSTRAINT FK_Sales_VentasDetalles_VentaId    FOREIGN KEY (VentaId)    REFERENCES Sales.Ventas(VentaId),
        CONSTRAINT FK_Sales_VentasDetalles_ProductoId FOREIGN KEY (ProductoId) REFERENCES Core.Productos(ProductoId)
    );

    CREATE INDEX IX_Sales_VentasDetalles_VentaId    ON Sales.VentasDetalles (VentaId);
    CREATE INDEX IX_Sales_VentasDetalles_ProductoId ON Sales.VentasDetalles (ProductoId);
END
GO

/* =========================================================
   4) Sales.Pagos
   ========================================================= */
IF OBJECT_ID('Sales.Pagos', 'U') IS NULL
BEGIN
    CREATE TABLE Sales.Pagos
    (
        PagoId              INT IDENTITY(1,1) NOT NULL,
        PagoNombre          NVARCHAR(150)     NULL,

        VentaId             INT              NOT NULL,
        ClienteId           INT              NOT NULL,
        SucursalId          INT              NOT NULL,

        Fecha               DATETIME         NOT NULL CONSTRAINT DF_Sales_Pagos_Fecha DEFAULT (GETDATE()),
        Comentario          NVARCHAR(300)     NULL,
        Total               DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Sales_Pagos_Total DEFAULT (0),

        -- Auditoría
        UsuarioNombre       NVARCHAR(150)     NULL,
        CreadoPor           INT              NOT NULL,
        FechaCreacion       DATETIME         NOT NULL CONSTRAINT DF_Sales_Pagos_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor          INT              NULL,
        FechaEdicion        DATETIME         NULL,
        EliminadoPor        INT              NULL,
        FechaEliminacion    DATETIME         NULL,
        EsActivo            BIT              NOT NULL CONSTRAINT DF_Sales_Pagos_EsActivo DEFAULT (1),

        CONSTRAINT PK_Sales_Pagos PRIMARY KEY (PagoId),
        CONSTRAINT FK_Sales_Pagos_VentaId    FOREIGN KEY (VentaId)    REFERENCES Sales.Ventas(VentaId),
        CONSTRAINT FK_Sales_Pagos_ClienteId  FOREIGN KEY (ClienteId)  REFERENCES Crm.Clientes(ClienteId),
        CONSTRAINT FK_Sales_Pagos_SucursalId FOREIGN KEY (SucursalId) REFERENCES Core.Sucursales(SucursalId)
    );

    CREATE INDEX IX_Sales_Pagos_VentaId   ON Sales.Pagos (VentaId);
    CREATE INDEX IX_Sales_Pagos_ClienteId ON Sales.Pagos (ClienteId);
    CREATE INDEX IX_Sales_Pagos_Fecha     ON Sales.Pagos (Fecha);
END
GO

/* =========================================================
   5) Sales.PagosDetalles
   ========================================================= */
IF OBJECT_ID('Sales.PagosDetalles', 'U') IS NULL
BEGIN
    CREATE TABLE Sales.PagosDetalles
    (
        PagoDetalleId         INT IDENTITY(1,1) NOT NULL,
        PagoDetalleNombre     NVARCHAR(150)     NULL,

        PagoId                INT              NOT NULL,
        MetodoPagoId          INT              NOT NULL,
        Monto                 DECIMAL(18,2)    NOT NULL CONSTRAINT DF_Sales_PagosDetalles_Monto DEFAULT (0),
        Referencia            NVARCHAR(120)    NULL,

        -- Auditoría
        UsuarioNombre         NVARCHAR(150)    NULL,
        CreadoPor             INT             NOT NULL,
        FechaCreacion         DATETIME        NOT NULL CONSTRAINT DF_Sales_PagosDetalles_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor            INT             NULL,
        FechaEdicion          DATETIME        NULL,
        EliminadoPor          INT             NULL,
        FechaEliminacion      DATETIME        NULL,
        EsActivo              BIT             NOT NULL CONSTRAINT DF_Sales_PagosDetalles_EsActivo DEFAULT (1),

        CONSTRAINT PK_Sales_PagosDetalles PRIMARY KEY (PagoDetalleId),
        CONSTRAINT FK_Sales_PagosDetalles_PagoId       FOREIGN KEY (PagoId)       REFERENCES Sales.Pagos(PagoId),
        CONSTRAINT FK_Sales_PagosDetalles_MetodoPagoId FOREIGN KEY (MetodoPagoId) REFERENCES Core.MetodosPagos(MetodoPagoId)
    );

    CREATE INDEX IX_Sales_PagosDetalles_PagoId       ON Sales.PagosDetalles (PagoId);
    CREATE INDEX IX_Sales_PagosDetalles_MetodoPagoId ON Sales.PagosDetalles (MetodoPagoId);
END
GO

/* =========================================================
   6) Sales.DevolucionesVentas
   ========================================================= */
IF OBJECT_ID('Sales.DevolucionesVentas', 'U') IS NULL
BEGIN
    CREATE TABLE Sales.DevolucionesVentas
    (
        DevolucionVentaId      INT IDENTITY(1,1) NOT NULL,
        DevolucionVentaNombre  NVARCHAR(150)     NULL,

        VentaId                INT              NOT NULL,
        ClienteId              INT              NOT NULL,
        SucursalId             INT              NOT NULL,
        AlmacenId              INT              NOT NULL,

        Fecha                  DATETIME         NOT NULL CONSTRAINT DF_Sales_DevolucionesVentas_Fecha DEFAULT (GETDATE()),
        Comentario             NVARCHAR(300)     NULL,
        Estado                 NVARCHAR(30)      NOT NULL CONSTRAINT DF_Sales_DevolucionesVentas_Estado DEFAULT ('Confirmada'),

        -- Auditoría
        UsuarioNombre          NVARCHAR(150)     NULL,
        CreadoPor              INT              NOT NULL,
        FechaCreacion          DATETIME         NOT NULL CONSTRAINT DF_Sales_DevolucionesVentas_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor             INT              NULL,
        FechaEdicion           DATETIME         NULL,
        EliminadoPor           INT              NULL,
        FechaEliminacion       DATETIME         NULL,
        EsActivo               BIT              NOT NULL CONSTRAINT DF_Sales_DevolucionesVentas_EsActivo DEFAULT (1),

        CONSTRAINT PK_Sales_DevolucionesVentas PRIMARY KEY (DevolucionVentaId),
        CONSTRAINT FK_Sales_DevolucionesVentas_VentaId    FOREIGN KEY (VentaId)    REFERENCES Sales.Ventas(VentaId),
        CONSTRAINT FK_Sales_DevolucionesVentas_ClienteId  FOREIGN KEY (ClienteId)  REFERENCES Crm.Clientes(ClienteId),
        CONSTRAINT FK_Sales_DevolucionesVentas_SucursalId FOREIGN KEY (SucursalId) REFERENCES Core.Sucursales(SucursalId),
        CONSTRAINT FK_Sales_DevolucionesVentas_AlmacenId  FOREIGN KEY (AlmacenId)  REFERENCES Core.Almacenes(AlmacenId)
    );

    CREATE INDEX IX_Sales_DevolucionesVentas_VentaId  ON Sales.DevolucionesVentas (VentaId);
    CREATE INDEX IX_Sales_DevolucionesVentas_ClienteId ON Sales.DevolucionesVentas (ClienteId);
    CREATE INDEX IX_Sales_DevolucionesVentas_Fecha    ON Sales.DevolucionesVentas (Fecha);
END
GO

/* =========================================================
   7) Sales.DevolucionesVentasDetalles
   ========================================================= */
IF OBJECT_ID('Sales.DevolucionesVentasDetalles', 'U') IS NULL
BEGIN
    CREATE TABLE Sales.DevolucionesVentasDetalles
    (
        DevolucionVentaDetalleId      INT IDENTITY(1,1) NOT NULL,
        DevolucionVentaDetalleNombre  NVARCHAR(150)     NULL,

        DevolucionVentaId             INT              NOT NULL,
        ProductoId                    INT              NOT NULL,

        Cantidad                      DECIMAL(18,4)    NOT NULL CONSTRAINT DF_Sales_DevolucionesVentasDetalles_Cantidad DEFAULT (0),

        -- Auditoría
        UsuarioNombre                 NVARCHAR(150)    NULL,
        CreadoPor                     INT             NOT NULL,
        FechaCreacion                 DATETIME        NOT NULL CONSTRAINT DF_Sales_DevolucionesVentasDetalles_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor                    INT             NULL,
        FechaEdicion                  DATETIME        NULL,
        EliminadoPor                  INT             NULL,
        FechaEliminacion              DATETIME        NULL,
        EsActivo                      BIT             NOT NULL CONSTRAINT DF_Sales_DevolucionesVentasDetalles_EsActivo DEFAULT (1),

        CONSTRAINT PK_Sales_DevolucionesVentasDetalles PRIMARY KEY (DevolucionVentaDetalleId),
        CONSTRAINT FK_Sales_DevolucionesVentasDetalles_DevolucionVentaId FOREIGN KEY (DevolucionVentaId) REFERENCES Sales.DevolucionesVentas(DevolucionVentaId),
        CONSTRAINT FK_Sales_DevolucionesVentasDetalles_ProductoId         FOREIGN KEY (ProductoId)        REFERENCES Core.Productos(ProductoId)
    );

    CREATE INDEX IX_Sales_DevolucionesVentasDetalles_DevolucionVentaId ON Sales.DevolucionesVentasDetalles (DevolucionVentaId);
    CREATE INDEX IX_Sales_DevolucionesVentasDetalles_ProductoId        ON Sales.DevolucionesVentasDetalles (ProductoId);
END
GO
/* =========================================================
   1) SCHEMA Finance
   ========================================================= */
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'Finance')
    EXEC('CREATE SCHEMA Finance');
GO

/* =========================================================
   2) Finance.CuentasPorCobrar
   ========================================================= */
IF OBJECT_ID('Finance.CuentasPorCobrar', 'U') IS NULL
BEGIN
    CREATE TABLE Finance.CuentasPorCobrar
    (
        CuentaPorCobrarId        INT IDENTITY(1,1) NOT NULL,
        CuentaPorCobrarNombre    NVARCHAR(150)     NULL,

        ClienteId                INT              NOT NULL,
        VentaId                  INT              NULL,

        Fecha                    DATETIME         NOT NULL CONSTRAINT DF_Finance_CuentasPorCobrar_Fecha DEFAULT (GETDATE()),
        FechaVencimiento         DATETIME         NULL,

        Monto                    DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Finance_CuentasPorCobrar_Monto DEFAULT (0),
        Saldo                    DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Finance_CuentasPorCobrar_Saldo DEFAULT (0),

        Estado                   NVARCHAR(30)      NOT NULL CONSTRAINT DF_Finance_CuentasPorCobrar_Estado DEFAULT ('Abierta'), -- Abierta/Pagada/Anulada
        Comentario               NVARCHAR(300)     NULL,

        -- Auditoría
        UsuarioNombre            NVARCHAR(150)     NULL,
        CreadoPor                INT              NOT NULL,
        FechaCreacion            DATETIME         NOT NULL CONSTRAINT DF_Finance_CuentasPorCobrar_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor               INT              NULL,
        FechaEdicion             DATETIME         NULL,
        EliminadoPor             INT              NULL,
        FechaEliminacion         DATETIME         NULL,
        EsActivo                 BIT              NOT NULL CONSTRAINT DF_Finance_CuentasPorCobrar_EsActivo DEFAULT (1),

        CONSTRAINT PK_Finance_CuentasPorCobrar PRIMARY KEY (CuentaPorCobrarId),
        CONSTRAINT FK_Finance_CuentasPorCobrar_ClienteId FOREIGN KEY (ClienteId) REFERENCES Crm.Clientes(ClienteId)
        -- VentaId: opcional, sin FK por ahora
    );

    CREATE INDEX IX_Finance_CuentasPorCobrar_ClienteId ON Finance.CuentasPorCobrar (ClienteId);
    CREATE INDEX IX_Finance_CuentasPorCobrar_VentaId   ON Finance.CuentasPorCobrar (VentaId);
    CREATE INDEX IX_Finance_CuentasPorCobrar_Estado    ON Finance.CuentasPorCobrar (Estado);

    -- 1 CXC activa por venta (si se usa)
    CREATE UNIQUE INDEX UX_Finance_CuentasPorCobrar_VentaId
        ON Finance.CuentasPorCobrar (VentaId)
        WHERE VentaId IS NOT NULL AND EsActivo = 1;
END
GO

/* =========================================================
   3) Finance.CxcMovimientos
   ========================================================= */
IF OBJECT_ID('Finance.CxcMovimientos', 'U') IS NULL
BEGIN
    CREATE TABLE Finance.CxcMovimientos
    (
        CxcMovimientoId        INT IDENTITY(1,1) NOT NULL,
        CxcMovimientoNombre    NVARCHAR(150)     NULL,

        CuentaPorCobrarId      INT              NOT NULL,
        Fecha                  DATETIME         NOT NULL CONSTRAINT DF_Finance_CxcMovimientos_Fecha DEFAULT (GETDATE()),
        Tipo                   NVARCHAR(30)      NOT NULL, -- Cargo/Abono/Ajuste/Anulacion
        Referencia             NVARCHAR(80)      NULL,

        Monto                  DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Finance_CxcMovimientos_Monto DEFAULT (0),

        -- Enlaces opcionales
        PagoId                 INT              NULL, -- Sales.Pagos
        VentaId                INT              NULL,

        Comentario             NVARCHAR(300)     NULL,

        -- Auditoría
        UsuarioNombre          NVARCHAR(150)     NULL,
        CreadoPor              INT              NOT NULL,
        FechaCreacion          DATETIME         NOT NULL CONSTRAINT DF_Finance_CxcMovimientos_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor             INT              NULL,
        FechaEdicion           DATETIME         NULL,
        EliminadoPor           INT              NULL,
        FechaEliminacion       DATETIME         NULL,
        EsActivo               BIT              NOT NULL CONSTRAINT DF_Finance_CxcMovimientos_EsActivo DEFAULT (1),

        CONSTRAINT PK_Finance_CxcMovimientos PRIMARY KEY (CxcMovimientoId),
        CONSTRAINT FK_Finance_CxcMovimientos_CuentaPorCobrarId FOREIGN KEY (CuentaPorCobrarId)
            REFERENCES Finance.CuentasPorCobrar(CuentaPorCobrarId)
    );

    CREATE INDEX IX_Finance_CxcMovimientos_CuentaPorCobrarId ON Finance.CxcMovimientos (CuentaPorCobrarId);
    CREATE INDEX IX_Finance_CxcMovimientos_Fecha             ON Finance.CxcMovimientos (Fecha);
    CREATE INDEX IX_Finance_CxcMovimientos_Tipo              ON Finance.CxcMovimientos (Tipo);
    CREATE INDEX IX_Finance_CxcMovimientos_PagoId            ON Finance.CxcMovimientos (PagoId);
END
GO

/* =========================================================
   4) Finance.CuentasPorPagar
   ========================================================= */
IF OBJECT_ID('Finance.CuentasPorPagar', 'U') IS NULL
BEGIN
    CREATE TABLE Finance.CuentasPorPagar
    (
        CuentaPorPagarId        INT IDENTITY(1,1) NOT NULL,
        CuentaPorPagarNombre    NVARCHAR(150)     NULL,

        ProveedorId             INT              NOT NULL,
        CompraId                INT              NULL,

        Fecha                   DATETIME         NOT NULL CONSTRAINT DF_Finance_CuentasPorPagar_Fecha DEFAULT (GETDATE()),
        FechaVencimiento        DATETIME         NULL,

        Monto                   DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Finance_CuentasPorPagar_Monto DEFAULT (0),
        Saldo                   DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Finance_CuentasPorPagar_Saldo DEFAULT (0),

        Estado                  NVARCHAR(30)      NOT NULL CONSTRAINT DF_Finance_CuentasPorPagar_Estado DEFAULT ('Abierta'), -- Abierta/Pagada/Anulada
        Comentario              NVARCHAR(300)     NULL,

        -- Auditoría
        UsuarioNombre           NVARCHAR(150)     NULL,
        CreadoPor               INT              NOT NULL,
        FechaCreacion           DATETIME         NOT NULL CONSTRAINT DF_Finance_CuentasPorPagar_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor              INT              NULL,
        FechaEdicion            DATETIME         NULL,
        EliminadoPor            INT              NULL,
        FechaEliminacion        DATETIME         NULL,
        EsActivo                BIT              NOT NULL CONSTRAINT DF_Finance_CuentasPorPagar_EsActivo DEFAULT (1),

        CONSTRAINT PK_Finance_CuentasPorPagar PRIMARY KEY (CuentaPorPagarId),
        CONSTRAINT FK_Finance_CuentasPorPagar_ProveedorId FOREIGN KEY (ProveedorId)
            REFERENCES Purchasing.Proveedores(ProveedorId)
        -- CompraId: opcional, sin FK por ahora
    );

    CREATE INDEX IX_Finance_CuentasPorPagar_ProveedorId ON Finance.CuentasPorPagar (ProveedorId);
    CREATE INDEX IX_Finance_CuentasPorPagar_CompraId    ON Finance.CuentasPorPagar (CompraId);
    CREATE INDEX IX_Finance_CuentasPorPagar_Estado      ON Finance.CuentasPorPagar (Estado);

    -- 1 CXP activa por compra (si se usa)
    CREATE UNIQUE INDEX UX_Finance_CuentasPorPagar_CompraId
        ON Finance.CuentasPorPagar (CompraId)
        WHERE CompraId IS NOT NULL AND EsActivo = 1;
END
GO

/* =========================================================
   5) Finance.CxpMovimientos
   ========================================================= */
IF OBJECT_ID('Finance.CxpMovimientos', 'U') IS NULL
BEGIN
    CREATE TABLE Finance.CxpMovimientos
    (
        CxpMovimientoId        INT IDENTITY(1,1) NOT NULL,
        CxpMovimientoNombre    NVARCHAR(150)     NULL,

        CuentaPorPagarId       INT              NOT NULL,
        Fecha                  DATETIME         NOT NULL CONSTRAINT DF_Finance_CxpMovimientos_Fecha DEFAULT (GETDATE()),
        Tipo                   NVARCHAR(30)      NOT NULL, -- Cargo/Abono/Ajuste/Anulacion
        Referencia             NVARCHAR(80)      NULL,

        Monto                  DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Finance_CxpMovimientos_Monto DEFAULT (0),

        -- Enlaces opcionales
        PagoProveedorId        INT              NULL, -- Purchasing.PagosProveedores
        CompraId               INT              NULL,

        Comentario             NVARCHAR(300)     NULL,

        -- Auditoría
        UsuarioNombre          NVARCHAR(150)     NULL,
        CreadoPor              INT              NOT NULL,
        FechaCreacion          DATETIME         NOT NULL CONSTRAINT DF_Finance_CxpMovimientos_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor             INT              NULL,
        FechaEdicion           DATETIME         NULL,
        EliminadoPor           INT              NULL,
        FechaEliminacion       DATETIME         NULL,
        EsActivo               BIT              NOT NULL CONSTRAINT DF_Finance_CxpMovimientos_EsActivo DEFAULT (1),

        CONSTRAINT PK_Finance_CxpMovimientos PRIMARY KEY (CxpMovimientoId),
        CONSTRAINT FK_Finance_CxpMovimientos_CuentaPorPagarId FOREIGN KEY (CuentaPorPagarId)
            REFERENCES Finance.CuentasPorPagar(CuentaPorPagarId)
    );

    CREATE INDEX IX_Finance_CxpMovimientos_CuentaPorPagarId ON Finance.CxpMovimientos (CuentaPorPagarId);
    CREATE INDEX IX_Finance_CxpMovimientos_Fecha            ON Finance.CxpMovimientos (Fecha);
    CREATE INDEX IX_Finance_CxpMovimientos_Tipo             ON Finance.CxpMovimientos (Tipo);
    CREATE INDEX IX_Finance_CxpMovimientos_PagoProveedorId   ON Finance.CxpMovimientos (PagoProveedorId);
END
GO

/* =========================================================
   1) SCHEMA Cash
   ========================================================= */
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'Cash')
    EXEC('CREATE SCHEMA Cash');
GO

/* =========================================================
   2) Cash.Cajas
   ========================================================= */
IF OBJECT_ID('Cash.Cajas', 'U') IS NULL
BEGIN
    CREATE TABLE Cash.Cajas
    (
        CajaId              INT IDENTITY(1,1) NOT NULL,
        CajaNombre          NVARCHAR(150)     NOT NULL,

        SucursalId          INT              NOT NULL,
        Codigo              NVARCHAR(50)      NULL,

        -- Auditoría
        UsuarioNombre       NVARCHAR(150)     NULL,
        CreadoPor           INT              NOT NULL,
        FechaCreacion       DATETIME         NOT NULL CONSTRAINT DF_Cash_Cajas_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor          INT              NULL,
        FechaEdicion        DATETIME         NULL,
        EliminadoPor        INT              NULL,
        FechaEliminacion    DATETIME         NULL,
        EsActivo            BIT              NOT NULL CONSTRAINT DF_Cash_Cajas_EsActivo DEFAULT (1),

        CONSTRAINT PK_Cash_Cajas PRIMARY KEY (CajaId),
        CONSTRAINT FK_Cash_Cajas_SucursalId FOREIGN KEY (SucursalId) REFERENCES Core.Sucursales(SucursalId)
    );

    CREATE UNIQUE INDEX UX_Cash_Cajas_CajaNombre
        ON Cash.Cajas (CajaNombre)
        WHERE EsActivo = 1;

    CREATE UNIQUE INDEX UX_Cash_Cajas_Codigo
        ON Cash.Cajas (SucursalId, Codigo)
        WHERE Codigo IS NOT NULL AND EsActivo = 1;

    CREATE INDEX IX_Cash_Cajas_SucursalId ON Cash.Cajas (SucursalId);
END
GO

/* =========================================================
   3) Cash.TurnosCajas
   ========================================================= */
IF OBJECT_ID('Cash.TurnosCajas', 'U') IS NULL
BEGIN
    CREATE TABLE Cash.TurnosCajas
    (
        TurnoCajaId         INT IDENTITY(1,1) NOT NULL,
        TurnoCajaNombre     NVARCHAR(150)     NULL,

        CajaId              INT              NOT NULL,
        UsuarioId           INT              NULL, -- operador (si quieres enlazar a Auth.Usuarios)

        FechaApertura       DATETIME         NOT NULL CONSTRAINT DF_Cash_TurnosCajas_FechaApertura DEFAULT (GETDATE()),
        FechaCierre         DATETIME         NULL,

        MontoApertura       DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Cash_TurnosCajas_MontoApertura DEFAULT (0),
        MontoCierre         DECIMAL(18,2)     NULL,

        Estado              NVARCHAR(30)      NOT NULL CONSTRAINT DF_Cash_TurnosCajas_Estado DEFAULT ('Abierto'), -- Abierto/Cerrado/Anulado
        Comentario          NVARCHAR(300)     NULL,

        -- Auditoría
        UsuarioNombre       NVARCHAR(150)     NULL,
        CreadoPor           INT              NOT NULL,
        FechaCreacion       DATETIME         NOT NULL CONSTRAINT DF_Cash_TurnosCajas_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor          INT              NULL,
        FechaEdicion        DATETIME         NULL,
        EliminadoPor        INT              NULL,
        FechaEliminacion    DATETIME         NULL,
        EsActivo            BIT              NOT NULL CONSTRAINT DF_Cash_TurnosCajas_EsActivo DEFAULT (1),

        CONSTRAINT PK_Cash_TurnosCajas PRIMARY KEY (TurnoCajaId),
        CONSTRAINT FK_Cash_TurnosCajas_CajaId FOREIGN KEY (CajaId) REFERENCES Cash.Cajas(CajaId)
        -- UsuarioId: sin FK por ahora para no forzar Auth en runtime
    );

    CREATE INDEX IX_Cash_TurnosCajas_CajaId        ON Cash.TurnosCajas (CajaId);
    CREATE INDEX IX_Cash_TurnosCajas_Estado        ON Cash.TurnosCajas (Estado);
    CREATE INDEX IX_Cash_TurnosCajas_FechaApertura ON Cash.TurnosCajas (FechaApertura);
END
GO

/* =========================================================
   4) Cash.MovimientosCajas
   ========================================================= */
IF OBJECT_ID('Cash.MovimientosCajas', 'U') IS NULL
BEGIN
    CREATE TABLE Cash.MovimientosCajas
    (
        MovimientoCajaId        INT IDENTITY(1,1) NOT NULL,
        MovimientoCajaNombre    NVARCHAR(150)     NULL,

        TurnoCajaId             INT              NOT NULL,
        Fecha                   DATETIME         NOT NULL CONSTRAINT DF_Cash_MovimientosCajas_Fecha DEFAULT (GETDATE()),
        Tipo                    NVARCHAR(30)      NOT NULL, -- Entrada/Salida
        Concepto                NVARCHAR(80)      NULL,     -- Venta, PagoProveedor, Retiro, Deposito, Ajuste
        Referencia              NVARCHAR(80)      NULL,

        MetodoPagoId            INT              NULL,      -- si es efectivo/tarjeta/etc.
        Monto                   DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Cash_MovimientosCajas_Monto DEFAULT (0),

        -- Enlaces opcionales
        VentaId                 INT              NULL,
        PagoId                  INT              NULL,
        CompraId                INT              NULL,
        PagoProveedorId         INT              NULL,

        Comentario              NVARCHAR(300)     NULL,

        -- Auditoría
        UsuarioNombre           NVARCHAR(150)     NULL,
        CreadoPor               INT              NOT NULL,
        FechaCreacion           DATETIME         NOT NULL CONSTRAINT DF_Cash_MovimientosCajas_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor              INT              NULL,
        FechaEdicion            DATETIME         NULL,
        EliminadoPor            INT              NULL,
        FechaEliminacion        DATETIME         NULL,
        EsActivo                BIT              NOT NULL CONSTRAINT DF_Cash_MovimientosCajas_EsActivo DEFAULT (1),

        CONSTRAINT PK_Cash_MovimientosCajas PRIMARY KEY (MovimientoCajaId),
        CONSTRAINT FK_Cash_MovimientosCajas_TurnoCajaId FOREIGN KEY (TurnoCajaId) REFERENCES Cash.TurnosCajas(TurnoCajaId),
        CONSTRAINT FK_Cash_MovimientosCajas_MetodoPagoId FOREIGN KEY (MetodoPagoId) REFERENCES Core.MetodosPagos(MetodoPagoId)
    );

    CREATE INDEX IX_Cash_MovimientosCajas_TurnoCajaId ON Cash.MovimientosCajas (TurnoCajaId);
    CREATE INDEX IX_Cash_MovimientosCajas_Fecha       ON Cash.MovimientosCajas (Fecha);
    CREATE INDEX IX_Cash_MovimientosCajas_Tipo        ON Cash.MovimientosCajas (Tipo);
END
GO

/* =========================================================
   5) Cash.ArqueosCajas
   ========================================================= */
IF OBJECT_ID('Cash.ArqueosCajas', 'U') IS NULL
BEGIN
    CREATE TABLE Cash.ArqueosCajas
    (
        ArqueoCajaId         INT IDENTITY(1,1) NOT NULL,
        ArqueoCajaNombre     NVARCHAR(150)     NULL,

        TurnoCajaId          INT              NOT NULL,
        Fecha                DATETIME         NOT NULL CONSTRAINT DF_Cash_ArqueosCajas_Fecha DEFAULT (GETDATE()),

        MontoSistema         DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Cash_ArqueosCajas_MontoSistema DEFAULT (0),
        MontoContado         DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Cash_ArqueosCajas_MontoContado DEFAULT (0),

        Diferencia           AS (ISNULL(MontoContado,0) - ISNULL(MontoSistema,0)) PERSISTED,

        Comentario           NVARCHAR(300)     NULL,
        Estado               NVARCHAR(30)      NOT NULL CONSTRAINT DF_Cash_ArqueosCajas_Estado DEFAULT ('Confirmado'),

        -- Auditoría
        UsuarioNombre        NVARCHAR(150)     NULL,
        CreadoPor            INT              NOT NULL,
        FechaCreacion        DATETIME         NOT NULL CONSTRAINT DF_Cash_ArqueosCajas_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor           INT              NULL,
        FechaEdicion         DATETIME         NULL,
        EliminadoPor         INT              NULL,
        FechaEliminacion     DATETIME         NULL,
        EsActivo             BIT              NOT NULL CONSTRAINT DF_Cash_ArqueosCajas_EsActivo DEFAULT (1),

        CONSTRAINT PK_Cash_ArqueosCajas PRIMARY KEY (ArqueoCajaId),
        CONSTRAINT FK_Cash_ArqueosCajas_TurnoCajaId FOREIGN KEY (TurnoCajaId) REFERENCES Cash.TurnosCajas(TurnoCajaId)
    );

    CREATE INDEX IX_Cash_ArqueosCajas_TurnoCajaId ON Cash.ArqueosCajas (TurnoCajaId);
    CREATE INDEX IX_Cash_ArqueosCajas_Fecha       ON Cash.ArqueosCajas (Fecha);
END
GO

/* =========================================================
   6) Cash.ArqueosCajasDetalles
   ========================================================= */
IF OBJECT_ID('Cash.ArqueosCajasDetalles', 'U') IS NULL
BEGIN
    CREATE TABLE Cash.ArqueosCajasDetalles
    (
        ArqueoCajaDetalleId        INT IDENTITY(1,1) NOT NULL,
        ArqueoCajaDetalleNombre    NVARCHAR(150)     NULL,

        ArqueoCajaId               INT              NOT NULL,
        MetodoPagoId               INT              NOT NULL,

        MontoSistema               DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Cash_ArqueosCajasDetalles_MontoSistema DEFAULT (0),
        MontoContado               DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Cash_ArqueosCajasDetalles_MontoContado DEFAULT (0),

        Diferencia                 AS (ISNULL(MontoContado,0) - ISNULL(MontoSistema,0)) PERSISTED,

        -- Auditoría
        UsuarioNombre              NVARCHAR(150)     NULL,
        CreadoPor                  INT              NOT NULL,
        FechaCreacion              DATETIME         NOT NULL CONSTRAINT DF_Cash_ArqueosCajasDetalles_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor                 INT              NULL,
        FechaEdicion               DATETIME         NULL,
        EliminadoPor               INT              NULL,
        FechaEliminacion           DATETIME         NULL,
        EsActivo                   BIT              NOT NULL CONSTRAINT DF_Cash_ArqueosCajasDetalles_EsActivo DEFAULT (1),

        CONSTRAINT PK_Cash_ArqueosCajasDetalles PRIMARY KEY (ArqueoCajaDetalleId),
        CONSTRAINT FK_Cash_ArqueosCajasDetalles_ArqueoCajaId FOREIGN KEY (ArqueoCajaId) REFERENCES Cash.ArqueosCajas(ArqueoCajaId),
        CONSTRAINT FK_Cash_ArqueosCajasDetalles_MetodoPagoId FOREIGN KEY (MetodoPagoId) REFERENCES Core.MetodosPagos(MetodoPagoId)
    );

    CREATE INDEX IX_Cash_ArqueosCajasDetalles_ArqueoCajaId ON Cash.ArqueosCajasDetalles (ArqueoCajaId);
    CREATE INDEX IX_Cash_ArqueosCajasDetalles_MetodoPagoId ON Cash.ArqueosCajasDetalles (MetodoPagoId);

    CREATE UNIQUE INDEX UX_Cash_ArqueosCajasDetalles_ArqueoCajaId_MetodoPagoId
        ON Cash.ArqueosCajasDetalles (ArqueoCajaId, MetodoPagoId)
        WHERE EsActivo = 1;
END
GO

/* =========================================================
   1) SCHEMA Fiscal
   ========================================================= */
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'Fiscal')
    EXEC('CREATE SCHEMA Fiscal');
GO

/* =========================================================
   2) Fiscal.SeriesComprobantes
   ========================================================= */
IF OBJECT_ID('Fiscal.SeriesComprobantes', 'U') IS NULL
BEGIN
    CREATE TABLE Fiscal.SeriesComprobantes
    (
        SerieComprobanteId        INT IDENTITY(1,1) NOT NULL,
        SerieComprobanteNombre    NVARCHAR(150)     NOT NULL,

        SucursalId                INT              NOT NULL,
        Tipo                      NVARCHAR(30)      NOT NULL, -- Ej: NCF, Factura, NotaCredito, etc.
        Prefijo                   NVARCHAR(20)      NULL,
        SecuenciaActual           INT              NOT NULL CONSTRAINT DF_Fiscal_SeriesComprobantes_SecuenciaActual DEFAULT (0),
        SecuenciaDesde            INT              NULL,
        SecuenciaHasta            INT              NULL,

        Estado                    NVARCHAR(30)      NOT NULL CONSTRAINT DF_Fiscal_SeriesComprobantes_Estado DEFAULT ('Activa'), -- Activa/Agotada/Inactiva

        -- Auditoría
        UsuarioNombre             NVARCHAR(150)     NULL,
        CreadoPor                 INT              NOT NULL,
        FechaCreacion             DATETIME         NOT NULL CONSTRAINT DF_Fiscal_SeriesComprobantes_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor                INT              NULL,
        FechaEdicion              DATETIME         NULL,
        EliminadoPor              INT              NULL,
        FechaEliminacion          DATETIME         NULL,
        EsActivo                  BIT              NOT NULL CONSTRAINT DF_Fiscal_SeriesComprobantes_EsActivo DEFAULT (1),

        CONSTRAINT PK_Fiscal_SeriesComprobantes PRIMARY KEY (SerieComprobanteId),
        CONSTRAINT FK_Fiscal_SeriesComprobantes_SucursalId FOREIGN KEY (SucursalId) REFERENCES Core.Sucursales(SucursalId)
    );

    CREATE INDEX IX_Fiscal_SeriesComprobantes_SucursalId ON Fiscal.SeriesComprobantes (SucursalId);

    CREATE UNIQUE INDEX UX_Fiscal_SeriesComprobantes_SucursalId_Tipo
        ON Fiscal.SeriesComprobantes (SucursalId, Tipo)
        WHERE EsActivo = 1;
END
GO

/* =========================================================
   3) Fiscal.ComprobantesFiscales
   ========================================================= */
IF OBJECT_ID('Fiscal.ComprobantesFiscales', 'U') IS NULL
BEGIN
    CREATE TABLE Fiscal.ComprobantesFiscales
    (
        ComprobanteFiscalId        INT IDENTITY(1,1) NOT NULL,
        ComprobanteFiscalNombre    NVARCHAR(150)     NULL,

        SerieComprobanteId         INT              NOT NULL,
        Numero                     NVARCHAR(80)      NOT NULL,
        Fecha                      DATETIME         NOT NULL CONSTRAINT DF_Fiscal_ComprobantesFiscales_Fecha DEFAULT (GETDATE()),

        Estado                     NVARCHAR(30)      NOT NULL CONSTRAINT DF_Fiscal_ComprobantesFiscales_Estado DEFAULT ('Emitido'), -- Emitido/Anulado

        -- Auditoría
        UsuarioNombre              NVARCHAR(150)     NULL,
        CreadoPor                  INT              NOT NULL,
        FechaCreacion              DATETIME         NOT NULL CONSTRAINT DF_Fiscal_ComprobantesFiscales_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor                 INT              NULL,
        FechaEdicion               DATETIME         NULL,
        EliminadoPor               INT              NULL,
        FechaEliminacion           DATETIME         NULL,
        EsActivo                   BIT              NOT NULL CONSTRAINT DF_Fiscal_ComprobantesFiscales_EsActivo DEFAULT (1),

        CONSTRAINT PK_Fiscal_ComprobantesFiscales PRIMARY KEY (ComprobanteFiscalId),
        CONSTRAINT FK_Fiscal_ComprobantesFiscales_SerieComprobanteId FOREIGN KEY (SerieComprobanteId)
            REFERENCES Fiscal.SeriesComprobantes(SerieComprobanteId)
    );

    CREATE INDEX IX_Fiscal_ComprobantesFiscales_SerieComprobanteId ON Fiscal.ComprobantesFiscales (SerieComprobanteId);
    CREATE INDEX IX_Fiscal_ComprobantesFiscales_Fecha              ON Fiscal.ComprobantesFiscales (Fecha);

    CREATE UNIQUE INDEX UX_Fiscal_ComprobantesFiscales_Numero
        ON Fiscal.ComprobantesFiscales (Numero)
        WHERE EsActivo = 1;
END
GO

/* =========================================================
   4) Fiscal.VentasComprobantes
   ========================================================= */
IF OBJECT_ID('Fiscal.VentasComprobantes', 'U') IS NULL
BEGIN
    CREATE TABLE Fiscal.VentasComprobantes
    (
        VentaComprobanteId        INT IDENTITY(1,1) NOT NULL,
        VentaComprobanteNombre    NVARCHAR(150)     NULL,

        VentaId                   INT              NOT NULL,
        ComprobanteFiscalId       INT              NOT NULL,

        -- Auditoría
        UsuarioNombre             NVARCHAR(150)     NULL,
        CreadoPor                 INT              NOT NULL,
        FechaCreacion             DATETIME         NOT NULL CONSTRAINT DF_Fiscal_VentasComprobantes_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor                INT              NULL,
        FechaEdicion              DATETIME         NULL,
        EliminadoPor              INT              NULL,
        FechaEliminacion          DATETIME         NULL,
        EsActivo                  BIT              NOT NULL CONSTRAINT DF_Fiscal_VentasComprobantes_EsActivo DEFAULT (1),

        CONSTRAINT PK_Fiscal_VentasComprobantes PRIMARY KEY (VentaComprobanteId),
        CONSTRAINT FK_Fiscal_VentasComprobantes_VentaId             FOREIGN KEY (VentaId)             REFERENCES Sales.Ventas(VentaId),
        CONSTRAINT FK_Fiscal_VentasComprobantes_ComprobanteFiscalId  FOREIGN KEY (ComprobanteFiscalId) REFERENCES Fiscal.ComprobantesFiscales(ComprobanteFiscalId)
    );

    CREATE UNIQUE INDEX UX_Fiscal_VentasComprobantes_VentaId
        ON Fiscal.VentasComprobantes (VentaId)
        WHERE EsActivo = 1;

    CREATE UNIQUE INDEX UX_Fiscal_VentasComprobantes_ComprobanteFiscalId
        ON Fiscal.VentasComprobantes (ComprobanteFiscalId)
        WHERE EsActivo = 1;

    CREATE INDEX IX_Fiscal_VentasComprobantes_VentaId ON Fiscal.VentasComprobantes (VentaId);
END
GO

/* =========================================================
   5) Fiscal.NotasCreditos
   ========================================================= */
IF OBJECT_ID('Fiscal.NotasCreditos', 'U') IS NULL
BEGIN
    CREATE TABLE Fiscal.NotasCreditos
    (
        NotaCreditoId           INT IDENTITY(1,1) NOT NULL,
        NotaCreditoNombre       NVARCHAR(150)     NULL,

        VentaId                 INT              NULL,
        DevolucionVentaId       INT              NULL,
        ComprobanteFiscalId     INT              NULL,

        Fecha                   DATETIME         NOT NULL CONSTRAINT DF_Fiscal_NotasCreditos_Fecha DEFAULT (GETDATE()),
        Motivo                  NVARCHAR(200)     NULL,
        Monto                   DECIMAL(18,2)     NOT NULL CONSTRAINT DF_Fiscal_NotasCreditos_Monto DEFAULT (0),
        Estado                  NVARCHAR(30)      NOT NULL CONSTRAINT DF_Fiscal_NotasCreditos_Estado DEFAULT ('Emitida'),

        -- Auditoría
        UsuarioNombre           NVARCHAR(150)     NULL,
        CreadoPor               INT              NOT NULL,
        FechaCreacion           DATETIME         NOT NULL CONSTRAINT DF_Fiscal_NotasCreditos_FechaCreacion DEFAULT (GETDATE()),
        EditadoPor              INT              NULL,
        FechaEdicion            DATETIME         NULL,
        EliminadoPor            INT              NULL,
        FechaEliminacion        DATETIME         NULL,
        EsActivo                BIT              NOT NULL CONSTRAINT DF_Fiscal_NotasCreditos_EsActivo DEFAULT (1),

        CONSTRAINT PK_Fiscal_NotasCreditos PRIMARY KEY (NotaCreditoId),
        CONSTRAINT FK_Fiscal_NotasCreditos_VentaId            FOREIGN KEY (VentaId)           REFERENCES Sales.Ventas(VentaId),
        CONSTRAINT FK_Fiscal_NotasCreditos_DevolucionVentaId  FOREIGN KEY (DevolucionVentaId) REFERENCES Sales.DevolucionesVentas(DevolucionVentaId),
        CONSTRAINT FK_Fiscal_NotasCreditos_ComprobanteFiscalId FOREIGN KEY (ComprobanteFiscalId) REFERENCES Fiscal.ComprobantesFiscales(ComprobanteFiscalId)
    );

    CREATE INDEX IX_Fiscal_NotasCreditos_VentaId            ON Fiscal.NotasCreditos (VentaId);
    CREATE INDEX IX_Fiscal_NotasCreditos_DevolucionVentaId  ON Fiscal.NotasCreditos (DevolucionVentaId);
    CREATE INDEX IX_Fiscal_NotasCreditos_ComprobanteFiscalId ON Fiscal.NotasCreditos (ComprobanteFiscalId);
    CREATE INDEX IX_Fiscal_NotasCreditos_Fecha              ON Fiscal.NotasCreditos (Fecha);
END
GO
