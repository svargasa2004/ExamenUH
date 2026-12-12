/* ==================================================================
   BASE DE DATOS DEL SISTEMA DE EXÁMENES

   Este archivo arma desde cero todo lo que el sistema necesita guardar:
   los usuarios, las preguntas, las respuestas y las notas de cada examen.

   Cómo usarlo: abrirlo en SQL Server Management Studio y presionar F5.
   Si la base ya existía, se borra y se vuelve a crear, así que siempre
   queda igual (ojo: se pierden los exámenes que se hayan hecho).
   ================================================================== */

USE master;
GO

-- Si la base ya existe, primero se desconecta a quien la esté usando y luego se borra.
IF DB_ID('ExamenDB') IS NOT NULL
BEGIN
    ALTER DATABASE ExamenDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE ExamenDB;
END
GO

CREATE DATABASE ExamenDB;
GO

USE ExamenDB;
GO

/* ==================================================================
   TABLAS
   Una tabla es como una hoja de Excel: cada fila es un registro y cada
   columna un dato. Las columnas que empiezan con "Id" son el número que
   identifica cada fila y sirven para relacionar una tabla con otra.
   ================================================================== */

-- Roles: el tipo de usuario (Administrador, Profesor o Alumno). Decide qué puede hacer cada quien.
CREATE TABLE dbo.Roles
(
    IdRol   INT IDENTITY(1,1) PRIMARY KEY,
    Nombre  NVARCHAR(50) NOT NULL CONSTRAINT UQ_Roles_Nombre UNIQUE
);

-- Tipos de identificación: cédula nacional, DIMEX o pasaporte.
CREATE TABLE dbo.Tipo
(
    IdTipo      INT IDENTITY(1,1) PRIMARY KEY,
    Descripcion NVARCHAR(50) NOT NULL CONSTRAINT UQ_Tipo_Descripcion UNIQUE
);

-- Personas: nombre, apellidos e identificación de cada persona.
-- Va separada de los usuarios porque alguien puede estar registrado sin tener cuenta para entrar.
CREATE TABLE dbo.Persona
(
    IdPersona      INT IDENTITY(1,1) PRIMARY KEY,
    IdTipo         INT NOT NULL CONSTRAINT FK_Persona_Tipo REFERENCES dbo.Tipo(IdTipo),
    Identificacion NVARCHAR(30) NOT NULL CONSTRAINT UQ_Persona_Identificacion UNIQUE,
    Nombre         NVARCHAR(60) NOT NULL,
    Apellidos      NVARCHAR(80) NOT NULL
);

-- Usuarios: las cuentas para entrar al sistema (correo, clave y rol).
-- La clave real nunca se guarda. Se guarda una versión "revuelta" (hash) que no se puede
-- devolver a la clave original; al iniciar sesión se revuelve lo que escribió la persona y se comparan.
-- La "sal" es un texto al azar distinto para cada usuario, para que dos claves iguales no se vean iguales.
CREATE TABLE dbo.Usuario
(
    IdUsuario    INT IDENTITY(1,1) PRIMARY KEY,
    IdPersona    INT NOT NULL CONSTRAINT FK_Usuario_Persona REFERENCES dbo.Persona(IdPersona)
                     CONSTRAINT UQ_Usuario_Persona UNIQUE,
    IdRol        INT NOT NULL CONSTRAINT FK_Usuario_Rol REFERENCES dbo.Roles(IdRol),
    Correo       NVARCHAR(120) NOT NULL CONSTRAINT UQ_Usuario_Correo UNIQUE,
    ClaveHash    VARBINARY(32) NOT NULL,
    Sal          NVARCHAR(32)  NOT NULL,
    Activo       BIT NOT NULL CONSTRAINT DF_Usuario_Activo DEFAULT 1,
    UltimoAcceso DATETIME2 NULL
);

-- Materias: C#, Física e Historia. El alumno elige una antes de empezar.
CREATE TABLE dbo.Materia
(
    IdMateria INT IDENTITY(1,1) PRIMARY KEY,
    Nombre    NVARCHAR(50) NOT NULL CONSTRAINT UQ_Materia_Nombre UNIQUE
);

-- Preguntas: el banco de preguntas, cada una dentro de una materia.
CREATE TABLE dbo.Pregunta
(
    IdPregunta  INT IDENTITY(1,1) PRIMARY KEY,
    IdMateria   INT NOT NULL CONSTRAINT FK_Pregunta_Materia REFERENCES dbo.Materia(IdMateria),
    Descripcion NVARCHAR(500) NOT NULL
);

-- Respuestas: las opciones de cada pregunta. "Correcta" vale 1 en la opción buena y 0 en las demás.
CREATE TABLE dbo.Respuesta
(
    IdRespuesta INT IDENTITY(1,1) PRIMARY KEY,
    IdPregunta  INT NOT NULL CONSTRAINT FK_Respuesta_Pregunta REFERENCES dbo.Pregunta(IdPregunta),
    Descripcion NVARCHAR(300) NOT NULL,
    Correcta    BIT NOT NULL CONSTRAINT DF_Respuesta_Correcta DEFAULT 0
);

-- Regla de seguridad: una pregunta nunca puede tener dos opciones marcadas como correctas.
CREATE UNIQUE INDEX UX_Respuesta_UnaCorrecta
    ON dbo.Respuesta(IdPregunta) WHERE Correcta = 1;

-- Intentos: cada vez que un alumno hace un examen. Guarda quién lo hizo, de qué materia,
-- cuándo empezó y terminó, cuántas acertó, la nota y si aprobó.
CREATE TABLE dbo.Intento
(
    IdIntento      INT IDENTITY(1,1) PRIMARY KEY,
    IdUsuario      INT NOT NULL CONSTRAINT FK_Intento_Usuario REFERENCES dbo.Usuario(IdUsuario),
    IdMateria      INT NOT NULL CONSTRAINT FK_Intento_Materia REFERENCES dbo.Materia(IdMateria),
    FechaInicio    DATETIME2 NOT NULL CONSTRAINT DF_Intento_FechaInicio DEFAULT SYSDATETIME(),
    FechaFin       DATETIME2 NULL,
    TotalPreguntas INT NOT NULL,
    Aciertos       INT NULL,
    Nota           DECIMAL(5,2) NULL,
    Aprobado       BIT NULL,
    Finalizado     BIT NOT NULL CONSTRAINT DF_Intento_Finalizado DEFAULT 0
);

-- Detalle del intento: una fila por cada pregunta del examen, con la opción que eligió el alumno.
-- Mientras no responda, la opción queda vacía. Así se puede revisar el examen pregunta por pregunta.
CREATE TABLE dbo.IntentoDetalle
(
    IdIntento   INT NOT NULL CONSTRAINT FK_Detalle_Intento REFERENCES dbo.Intento(IdIntento),
    IdPregunta  INT NOT NULL CONSTRAINT FK_Detalle_Pregunta REFERENCES dbo.Pregunta(IdPregunta),
    Orden       INT NOT NULL,
    IdRespuesta INT NULL CONSTRAINT FK_Detalle_Respuesta REFERENCES dbo.Respuesta(IdRespuesta),
    CONSTRAINT PK_IntentoDetalle PRIMARY KEY (IdIntento, IdPregunta)
);
GO

/* ==================================================================
   PROCEDIMIENTOS ALMACENADOS
   Un procedimiento es una instrucción guardada en la base con nombre propio
   (por ejemplo, "agregar un rol"). La página nunca escribe SQL: siempre
   llama a uno de estos procedimientos y le pasa los datos aparte, lo que
   evita que alguien meta instrucciones dañinas escribiendo en un formulario.

   Cuando algo no se permite (un correo repetido, borrar algo en uso), el
   procedimiento responde con un mensaje que la página le muestra al usuario.
   La línea SET XACT_ABORT ON hace que, si algo falla a medio camino, se
   deshaga todo lo de ese paso y no quede información a medias.
   ================================================================== */

-- ROLES ----------------------------------------------------------------

-- Lista todos los roles.
CREATE PROCEDURE dbo.sp_Rol_Listar
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT IdRol, Nombre FROM dbo.Roles ORDER BY Nombre;
END
GO

-- Agrega un rol. No permite dos roles con el mismo nombre.
CREATE PROCEDURE dbo.sp_Rol_Insertar
    @Nombre NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF EXISTS (SELECT 1 FROM dbo.Roles WHERE Nombre = @Nombre)
        THROW 50001, N'Ya existe un rol con ese nombre.', 1;
    INSERT INTO dbo.Roles (Nombre) VALUES (@Nombre);
END
GO

-- Cambia el nombre de un rol.
CREATE PROCEDURE dbo.sp_Rol_Actualizar
    @IdRol  INT,
    @Nombre NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF EXISTS (SELECT 1 FROM dbo.Roles WHERE Nombre = @Nombre AND IdRol <> @IdRol)
        THROW 50001, N'Ya existe un rol con ese nombre.', 1;
    UPDATE dbo.Roles SET Nombre = @Nombre WHERE IdRol = @IdRol;
END
GO

-- Borra un rol, solo si ningún usuario lo tiene asignado.
CREATE PROCEDURE dbo.sp_Rol_Eliminar
    @IdRol INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF EXISTS (SELECT 1 FROM dbo.Usuario WHERE IdRol = @IdRol)
        THROW 50001, N'No se puede eliminar: hay usuarios con este rol.', 1;
    DELETE FROM dbo.Roles WHERE IdRol = @IdRol;
END
GO

-- TIPOS DE IDENTIFICACIÓN ----------------------------------------------

-- Lista todos los tipos de identificación.
CREATE PROCEDURE dbo.sp_Tipo_Listar
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT IdTipo, Descripcion FROM dbo.Tipo ORDER BY Descripcion;
END
GO

-- Agrega un tipo de identificación. No permite repetidos.
CREATE PROCEDURE dbo.sp_Tipo_Insertar
    @Descripcion NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF EXISTS (SELECT 1 FROM dbo.Tipo WHERE Descripcion = @Descripcion)
        THROW 50001, N'Ya existe un tipo con esa descripción.', 1;
    INSERT INTO dbo.Tipo (Descripcion) VALUES (@Descripcion);
END
GO

-- Cambia la descripción de un tipo de identificación.
CREATE PROCEDURE dbo.sp_Tipo_Actualizar
    @IdTipo      INT,
    @Descripcion NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF EXISTS (SELECT 1 FROM dbo.Tipo WHERE Descripcion = @Descripcion AND IdTipo <> @IdTipo)
        THROW 50001, N'Ya existe un tipo con esa descripción.', 1;
    UPDATE dbo.Tipo SET Descripcion = @Descripcion WHERE IdTipo = @IdTipo;
END
GO

-- Borra un tipo de identificación, solo si ninguna persona lo usa.
CREATE PROCEDURE dbo.sp_Tipo_Eliminar
    @IdTipo INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF EXISTS (SELECT 1 FROM dbo.Persona WHERE IdTipo = @IdTipo)
        THROW 50001, N'No se puede eliminar: hay personas con este tipo de identificación.', 1;
    DELETE FROM dbo.Tipo WHERE IdTipo = @IdTipo;
END
GO

-- PERSONAS --------------------------------------------------------------

-- Lista todas las personas con el nombre de su tipo de identificación.
CREATE PROCEDURE dbo.sp_Persona_Listar
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT p.IdPersona, p.IdTipo, t.Descripcion AS Tipo, p.Identificacion, p.Nombre, p.Apellidos
    FROM dbo.Persona p
    INNER JOIN dbo.Tipo t ON t.IdTipo = p.IdTipo
    ORDER BY p.Apellidos, p.Nombre;
END
GO

-- Agrega una persona. No permite dos personas con la misma identificación.
CREATE PROCEDURE dbo.sp_Persona_Insertar
    @IdTipo         INT,
    @Identificacion NVARCHAR(30),
    @Nombre         NVARCHAR(60),
    @Apellidos      NVARCHAR(80)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF EXISTS (SELECT 1 FROM dbo.Persona WHERE Identificacion = @Identificacion)
        THROW 50001, N'Ya existe una persona con esa identificación.', 1;
    INSERT INTO dbo.Persona (IdTipo, Identificacion, Nombre, Apellidos)
    VALUES (@IdTipo, @Identificacion, @Nombre, @Apellidos);
END
GO

-- Cambia los datos de una persona.
CREATE PROCEDURE dbo.sp_Persona_Actualizar
    @IdPersona      INT,
    @IdTipo         INT,
    @Identificacion NVARCHAR(30),
    @Nombre         NVARCHAR(60),
    @Apellidos      NVARCHAR(80)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF EXISTS (SELECT 1 FROM dbo.Persona WHERE Identificacion = @Identificacion AND IdPersona <> @IdPersona)
        THROW 50001, N'Ya existe una persona con esa identificación.', 1;
    UPDATE dbo.Persona
    SET IdTipo = @IdTipo, Identificacion = @Identificacion, Nombre = @Nombre, Apellidos = @Apellidos
    WHERE IdPersona = @IdPersona;
END
GO

-- Borra una persona, solo si no tiene una cuenta de usuario.
CREATE PROCEDURE dbo.sp_Persona_Eliminar
    @IdPersona INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF EXISTS (SELECT 1 FROM dbo.Usuario WHERE IdPersona = @IdPersona)
        THROW 50001, N'No se puede eliminar: la persona tiene un usuario. Elimine primero el usuario.', 1;
    DELETE FROM dbo.Persona WHERE IdPersona = @IdPersona;
END
GO

-- USUARIOS --------------------------------------------------------------

-- Lista los usuarios con su nombre y rol (sin mostrar nada de la clave).
CREATE PROCEDURE dbo.sp_Usuario_Listar
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT u.IdUsuario, u.IdPersona, p.Nombre + N' ' + p.Apellidos AS NombreCompleto,
           u.IdRol, r.Nombre AS Rol, u.Correo, u.Activo, u.UltimoAcceso
    FROM dbo.Usuario u
    INNER JOIN dbo.Persona p ON p.IdPersona = u.IdPersona
    INNER JOIN dbo.Roles r   ON r.IdRol = u.IdRol
    ORDER BY p.Apellidos, p.Nombre;
END
GO

-- Busca un usuario por su correo. Lo usa el inicio de sesión para comparar la clave.
CREATE PROCEDURE dbo.sp_Usuario_ObtenerPorCorreo
    @Correo NVARCHAR(120)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT u.IdUsuario, u.IdPersona, p.Nombre + N' ' + p.Apellidos AS NombreCompleto,
           u.IdRol, r.Nombre AS Rol, u.Correo, u.Activo, u.UltimoAcceso, u.ClaveHash, u.Sal
    FROM dbo.Usuario u
    INNER JOIN dbo.Persona p ON p.IdPersona = u.IdPersona
    INNER JOIN dbo.Roles r   ON r.IdRol = u.IdRol
    WHERE u.Correo = @Correo;
END
GO

-- Anota la fecha y hora en que el usuario entró por última vez.
CREATE PROCEDURE dbo.sp_Usuario_RegistrarAcceso
    @IdUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    UPDATE dbo.Usuario SET UltimoAcceso = SYSDATETIME() WHERE IdUsuario = @IdUsuario;
END
GO

-- Crea una cuenta. No permite correos repetidos ni dos cuentas para la misma persona.
CREATE PROCEDURE dbo.sp_Usuario_Insertar
    @IdPersona INT,
    @IdRol     INT,
    @Correo    NVARCHAR(120),
    @ClaveHash VARBINARY(32),
    @Sal       NVARCHAR(32),
    @Activo    BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF EXISTS (SELECT 1 FROM dbo.Usuario WHERE Correo = @Correo)
        THROW 50001, N'Ese correo ya está registrado.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Usuario WHERE IdPersona = @IdPersona)
        THROW 50001, N'Esa persona ya tiene un usuario.', 1;
    INSERT INTO dbo.Usuario (IdPersona, IdRol, Correo, ClaveHash, Sal, Activo)
    VALUES (@IdPersona, @IdRol, @Correo, @ClaveHash, @Sal, @Activo);
END
GO

-- Cambia la persona, el correo, el rol o si la cuenta está activa.
CREATE PROCEDURE dbo.sp_Usuario_Actualizar
    @IdUsuario INT,
    @IdPersona INT,
    @IdRol     INT,
    @Correo    NVARCHAR(120),
    @Activo    BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF EXISTS (SELECT 1 FROM dbo.Usuario WHERE Correo = @Correo AND IdUsuario <> @IdUsuario)
        THROW 50001, N'Ese correo ya está registrado.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Usuario WHERE IdPersona = @IdPersona AND IdUsuario <> @IdUsuario)
        THROW 50001, N'Esa persona ya tiene un usuario.', 1;
    UPDATE dbo.Usuario
    SET IdPersona = @IdPersona, IdRol = @IdRol, Correo = @Correo, Activo = @Activo
    WHERE IdUsuario = @IdUsuario;
END
GO

-- Cambia la clave de un usuario (guarda la nueva clave revuelta y su sal).
CREATE PROCEDURE dbo.sp_Usuario_CambiarClave
    @IdUsuario INT,
    @ClaveHash VARBINARY(32),
    @Sal       NVARCHAR(32)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    UPDATE dbo.Usuario SET ClaveHash = @ClaveHash, Sal = @Sal WHERE IdUsuario = @IdUsuario;
END
GO

-- Borra una cuenta, solo si no ha hecho exámenes. Si ya hizo alguno, se puede desactivar.
CREATE PROCEDURE dbo.sp_Usuario_Eliminar
    @IdUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF EXISTS (SELECT 1 FROM dbo.Intento WHERE IdUsuario = @IdUsuario)
        THROW 50001, N'No se puede eliminar: el usuario tiene exámenes registrados. Puede desactivarlo.', 1;
    DELETE FROM dbo.Usuario WHERE IdUsuario = @IdUsuario;
END
GO

-- MATERIAS --------------------------------------------------------------

-- Lista las materias para que el alumno escoja, con cuántas preguntas listas tiene cada una.
CREATE PROCEDURE dbo.sp_Materia_Listar
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT m.IdMateria, m.Nombre,
           (SELECT COUNT(*) FROM dbo.Pregunta p
            WHERE p.IdMateria = m.IdMateria
              AND (SELECT COUNT(*) FROM dbo.Respuesta r WHERE r.IdPregunta = p.IdPregunta) >= 2
              AND (SELECT COUNT(*) FROM dbo.Respuesta r WHERE r.IdPregunta = p.IdPregunta AND r.Correcta = 1) = 1
           ) AS CantidadPreguntas
    FROM dbo.Materia m
    ORDER BY m.IdMateria;
END
GO

-- PREGUNTAS -------------------------------------------------------------

-- Lista las preguntas de una materia (o de todas si se pasa 0), con cuántas opciones
-- tiene cada una y cuántas están marcadas como correctas.
CREATE PROCEDURE dbo.sp_Pregunta_Listar
    @IdMateria INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT p.IdPregunta, p.IdMateria, m.Nombre AS Materia, p.Descripcion,
           (SELECT COUNT(*) FROM dbo.Respuesta r WHERE r.IdPregunta = p.IdPregunta) AS CantidadOpciones,
           (SELECT COUNT(*) FROM dbo.Respuesta r WHERE r.IdPregunta = p.IdPregunta AND r.Correcta = 1) AS CantidadCorrectas
    FROM dbo.Pregunta p
    INNER JOIN dbo.Materia m ON m.IdMateria = p.IdMateria
    WHERE @IdMateria = 0 OR p.IdMateria = @IdMateria
    ORDER BY m.Nombre, p.IdPregunta;
END
GO

-- Trae los datos de una sola pregunta.
CREATE PROCEDURE dbo.sp_Pregunta_Obtener
    @IdPregunta INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT p.IdPregunta, p.IdMateria, m.Nombre AS Materia, p.Descripcion,
           (SELECT COUNT(*) FROM dbo.Respuesta r WHERE r.IdPregunta = p.IdPregunta) AS CantidadOpciones,
           (SELECT COUNT(*) FROM dbo.Respuesta r WHERE r.IdPregunta = p.IdPregunta AND r.Correcta = 1) AS CantidadCorrectas
    FROM dbo.Pregunta p
    INNER JOIN dbo.Materia m ON m.IdMateria = p.IdMateria
    WHERE p.IdPregunta = @IdPregunta;
END
GO

-- Agrega una pregunta y devuelve su número, para poder agregarle las opciones enseguida.
CREATE PROCEDURE dbo.sp_Pregunta_Insertar
    @IdMateria   INT,
    @Descripcion NVARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@IdMateria, @Descripcion);
    SELECT CAST(SCOPE_IDENTITY() AS INT) AS IdPregunta;
END
GO

-- Cambia el texto o la materia de una pregunta.
CREATE PROCEDURE dbo.sp_Pregunta_Actualizar
    @IdPregunta  INT,
    @IdMateria   INT,
    @Descripcion NVARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    UPDATE dbo.Pregunta SET IdMateria = @IdMateria, Descripcion = @Descripcion
    WHERE IdPregunta = @IdPregunta;
END
GO

-- Borra una pregunta junto con sus opciones, solo si nunca ha salido en un examen
-- (si ya salió, borrarla dañaría las notas guardadas).
CREATE PROCEDURE dbo.sp_Pregunta_Eliminar
    @IdPregunta INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF EXISTS (SELECT 1 FROM dbo.IntentoDetalle WHERE IdPregunta = @IdPregunta)
        THROW 50001, N'No se puede eliminar: la pregunta ya aparece en exámenes realizados.', 1;

    BEGIN TRANSACTION;
        DELETE FROM dbo.Respuesta WHERE IdPregunta = @IdPregunta;
        DELETE FROM dbo.Pregunta  WHERE IdPregunta = @IdPregunta;
    COMMIT TRANSACTION;
END
GO

-- OPCIONES DE RESPUESTA -------------------------------------------------

-- Lista las opciones de una pregunta.
CREATE PROCEDURE dbo.sp_Respuesta_ListarPorPregunta
    @IdPregunta INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT IdRespuesta, IdPregunta, Descripcion, Correcta
    FROM dbo.Respuesta
    WHERE IdPregunta = @IdPregunta
    ORDER BY IdRespuesta;
END
GO

-- Agrega una opción. Si se marca como correcta, las demás opciones de esa pregunta
-- dejan de serlo. No se permite si la pregunta ya salió en un examen.
CREATE PROCEDURE dbo.sp_Respuesta_Insertar
    @IdPregunta  INT,
    @Descripcion NVARCHAR(300),
    @Correcta    BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF EXISTS (SELECT 1 FROM dbo.IntentoDetalle WHERE IdPregunta = @IdPregunta)
        THROW 50001, N'No se pueden cambiar las opciones: la pregunta ya aparece en exámenes realizados.', 1;

    BEGIN TRANSACTION;
        IF @Correcta = 1
            UPDATE dbo.Respuesta SET Correcta = 0 WHERE IdPregunta = @IdPregunta;
        INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta)
        VALUES (@IdPregunta, @Descripcion, @Correcta);
    COMMIT TRANSACTION;
END
GO

-- Cambia una opción, con las mismas reglas que al agregarla.
CREATE PROCEDURE dbo.sp_Respuesta_Actualizar
    @IdRespuesta INT,
    @Descripcion NVARCHAR(300),
    @Correcta    BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @IdPregunta INT = (SELECT IdPregunta FROM dbo.Respuesta WHERE IdRespuesta = @IdRespuesta);

    IF EXISTS (SELECT 1 FROM dbo.IntentoDetalle WHERE IdPregunta = @IdPregunta)
        THROW 50001, N'No se pueden cambiar las opciones: la pregunta ya aparece en exámenes realizados.', 1;

    BEGIN TRANSACTION;
        IF @Correcta = 1
            UPDATE dbo.Respuesta SET Correcta = 0
            WHERE IdPregunta = @IdPregunta AND IdRespuesta <> @IdRespuesta;
        UPDATE dbo.Respuesta SET Descripcion = @Descripcion, Correcta = @Correcta
        WHERE IdRespuesta = @IdRespuesta;
    COMMIT TRANSACTION;
END
GO

-- Borra una opción, solo si la pregunta nunca ha salido en un examen.
CREATE PROCEDURE dbo.sp_Respuesta_Eliminar
    @IdRespuesta INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @IdPregunta INT = (SELECT IdPregunta FROM dbo.Respuesta WHERE IdRespuesta = @IdRespuesta);

    IF EXISTS (SELECT 1 FROM dbo.IntentoDetalle WHERE IdPregunta = @IdPregunta)
        THROW 50001, N'No se pueden cambiar las opciones: la pregunta ya aparece en exámenes realizados.', 1;

    DELETE FROM dbo.Respuesta WHERE IdRespuesta = @IdRespuesta;
END
GO

-- EXÁMENES --------------------------------------------------------------

-- Empieza un examen: crea el intento y le asigna todas las preguntas de la materia que estén
-- completas (al menos 2 opciones y 1 correcta). Devuelve el número del intento.
CREATE PROCEDURE dbo.sp_Intento_Iniciar
    @IdUsuario INT,
    @IdMateria INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Total INT =
    (
        SELECT COUNT(*) FROM dbo.Pregunta p
        WHERE p.IdMateria = @IdMateria
          AND (SELECT COUNT(*) FROM dbo.Respuesta r WHERE r.IdPregunta = p.IdPregunta) >= 2
          AND (SELECT COUNT(*) FROM dbo.Respuesta r WHERE r.IdPregunta = p.IdPregunta AND r.Correcta = 1) = 1
    );

    IF @Total = 0
        THROW 50001, N'Esta materia todavía no tiene preguntas listas.', 1;

    DECLARE @IdIntento INT;

    BEGIN TRANSACTION;
        INSERT INTO dbo.Intento (IdUsuario, IdMateria, TotalPreguntas)
        VALUES (@IdUsuario, @IdMateria, @Total);

        SET @IdIntento = SCOPE_IDENTITY();

        INSERT INTO dbo.IntentoDetalle (IdIntento, IdPregunta, Orden)
        SELECT @IdIntento, p.IdPregunta, ROW_NUMBER() OVER (ORDER BY p.IdPregunta)
        FROM dbo.Pregunta p
        WHERE p.IdMateria = @IdMateria
          AND (SELECT COUNT(*) FROM dbo.Respuesta r WHERE r.IdPregunta = p.IdPregunta) >= 2
          AND (SELECT COUNT(*) FROM dbo.Respuesta r WHERE r.IdPregunta = p.IdPregunta AND r.Correcta = 1) = 1;
    COMMIT TRANSACTION;

    SELECT @IdIntento AS IdIntento;
END
GO

-- Trae los datos generales de un examen: alumno, materia, fechas y nota.
CREATE PROCEDURE dbo.sp_Intento_Obtener
    @IdIntento INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT i.IdIntento, i.IdUsuario, p.Nombre + N' ' + p.Apellidos AS Estudiante,
           i.IdMateria, m.Nombre AS Materia, i.FechaInicio, i.FechaFin,
           i.TotalPreguntas, i.Aciertos, i.Nota, i.Aprobado, i.Finalizado
    FROM dbo.Intento i
    INNER JOIN dbo.Usuario u ON u.IdUsuario = i.IdUsuario
    INNER JOIN dbo.Persona p ON p.IdPersona = u.IdPersona
    INNER JOIN dbo.Materia m ON m.IdMateria = i.IdMateria
    WHERE i.IdIntento = @IdIntento;
END
GO

-- Trae las preguntas de un examen en orden, con lo que el alumno ya respondió.
-- Solo funciona si el examen es de ese alumno.
CREATE PROCEDURE dbo.sp_Intento_Preguntas
    @IdIntento INT,
    @IdUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT d.Orden, d.IdPregunta, p.Descripcion, d.IdRespuesta
    FROM dbo.IntentoDetalle d
    INNER JOIN dbo.Intento i  ON i.IdIntento = d.IdIntento
    INNER JOIN dbo.Pregunta p ON p.IdPregunta = d.IdPregunta
    WHERE d.IdIntento = @IdIntento AND i.IdUsuario = @IdUsuario
    ORDER BY d.Orden;
END
GO

-- Guarda la opción que eligió el alumno. Si cambia de opinión, la nueva reemplaza a la
-- anterior (no se suman puntos). No deja responder un examen ya terminado ni uno de otra persona.
CREATE PROCEDURE dbo.sp_Intento_GuardarRespuesta
    @IdIntento   INT,
    @IdUsuario   INT,
    @IdPregunta  INT,
    @IdRespuesta INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Intento
                   WHERE IdIntento = @IdIntento AND IdUsuario = @IdUsuario AND Finalizado = 0)
        THROW 50001, N'Este examen ya terminó o no le pertenece.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.Respuesta
                   WHERE IdRespuesta = @IdRespuesta AND IdPregunta = @IdPregunta)
        THROW 50001, N'La respuesta no corresponde a la pregunta.', 1;

    UPDATE dbo.IntentoDetalle
    SET IdRespuesta = @IdRespuesta
    WHERE IdIntento = @IdIntento AND IdPregunta = @IdPregunta;
END
GO

-- Resultado pregunta por pregunta: qué respondió el alumno, si acertó y cuál era la correcta.
CREATE PROCEDURE dbo.sp_Intento_Detalle
    @IdIntento INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT d.Orden, d.IdPregunta, p.Descripcion AS Pregunta,
           ISNULL(elegida.Descripcion, N'Sin responder') AS RespuestaElegida,
           CAST(ISNULL(elegida.Correcta, 0) AS BIT) AS EsCorrecta,
           correcta.Descripcion AS RespuestaCorrecta
    FROM dbo.IntentoDetalle d
    INNER JOIN dbo.Pregunta p ON p.IdPregunta = d.IdPregunta
    LEFT JOIN dbo.Respuesta elegida  ON elegida.IdRespuesta = d.IdRespuesta
    LEFT JOIN dbo.Respuesta correcta ON correcta.IdPregunta = d.IdPregunta AND correcta.Correcta = 1
    WHERE d.IdIntento = @IdIntento
    ORDER BY d.Orden;
END
GO

-- Guarda la nota final. La nota la calcula el programa; aquí solo se guarda, y una sola
-- vez: un examen ya calificado no se puede volver a calificar.
CREATE PROCEDURE dbo.sp_Intento_Finalizar
    @IdIntento INT,
    @IdUsuario INT,
    @Aciertos  INT,
    @Nota      DECIMAL(5,2),
    @Aprobado  BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    UPDATE dbo.Intento
    SET Aciertos = @Aciertos, Nota = @Nota, Aprobado = @Aprobado,
        Finalizado = 1, FechaFin = SYSDATETIME()
    WHERE IdIntento = @IdIntento AND IdUsuario = @IdUsuario AND Finalizado = 0;

    IF @@ROWCOUNT = 0
        THROW 50001, N'Este examen ya fue calificado.', 1;
END
GO

-- Historial de exámenes: los de un alumno, o los de todos si se pasa 0 (profesor y administrador).
CREATE PROCEDURE dbo.sp_Intento_Listar
    @IdUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT i.IdIntento, i.IdUsuario, p.Nombre + N' ' + p.Apellidos AS Estudiante,
           i.IdMateria, m.Nombre AS Materia, i.FechaInicio, i.FechaFin,
           i.TotalPreguntas, i.Aciertos, i.Nota, i.Aprobado, i.Finalizado
    FROM dbo.Intento i
    INNER JOIN dbo.Usuario u ON u.IdUsuario = i.IdUsuario
    INNER JOIN dbo.Persona p ON p.IdPersona = u.IdPersona
    INNER JOIN dbo.Materia m ON m.IdMateria = i.IdMateria
    WHERE @IdUsuario = 0 OR i.IdUsuario = @IdUsuario
    ORDER BY i.FechaInicio DESC;
END
GO

/* ==================================================================
   DATOS INICIALES
   Lo mínimo para que el sistema funcione apenas se crea la base:
   los tres roles, los tipos de identificación, las materias y las personas.
   ================================================================== */

INSERT INTO dbo.Roles (Nombre) VALUES (N'Administrador'), (N'Profesor'), (N'Alumno');
INSERT INTO dbo.Tipo (Descripcion) VALUES (N'Cédula nacional'), (N'DIMEX'), (N'Pasaporte');
INSERT INTO dbo.Materia (Nombre) VALUES (N'C#'), (N'Física'), (N'Historia');

INSERT INTO dbo.Persona (IdTipo, Identificacion, Nombre, Apellidos) VALUES
(1, N'101110111', N'Ana',            N'Administradora Mora'),
(1, N'202220222', N'Alexander',      N'Benjamin'),
(1, N'303330333', N'Sebastian',      N'Vargas Alvarado'),
(1, N'404440444', N'Alison Mariana', N'Brenes Mora'),
(1, N'505550555', N'Keilor',         N'Jiménez García'),
(1, N'606660666', N'Sebastian',      N'Sibaja Fonseca');
GO

-- Cuentas de prueba. Cada una tiene su propia clave:
--   Administrador  admin@uh.ac.cr                Admin123*
--   Profesor       alexander.benjamin@uh.ac.cr   Benjamin2026*
--   Alumno         sebastian.vargas@uh.ac.cr     Vargas2026*
--   Alumno         alison.brenes@uh.ac.cr        Brenes2026*
--   Alumno         keilor.jimenez@uh.ac.cr       Jimenez2026*
--   Alumno         sebastian.sibaja@uh.ac.cr     Sibaja2026*
-- Para cada cuenta se crea una sal al azar y se guarda la clave revuelta, igual que hace el programa.
DECLARE @sal NVARCHAR(32);

SET @sal = LEFT(REPLACE(CONVERT(NVARCHAR(36), NEWID()), N'-', N''), 32);
INSERT INTO dbo.Usuario (IdPersona, IdRol, Correo, ClaveHash, Sal)
VALUES (1, 1, N'admin@uh.ac.cr', HASHBYTES('SHA2_256', @sal + N'Admin123*'), @sal);

SET @sal = LEFT(REPLACE(CONVERT(NVARCHAR(36), NEWID()), N'-', N''), 32);
INSERT INTO dbo.Usuario (IdPersona, IdRol, Correo, ClaveHash, Sal)
VALUES (2, 2, N'alexander.benjamin@uh.ac.cr', HASHBYTES('SHA2_256', @sal + N'Benjamin2026*'), @sal);

SET @sal = LEFT(REPLACE(CONVERT(NVARCHAR(36), NEWID()), N'-', N''), 32);
INSERT INTO dbo.Usuario (IdPersona, IdRol, Correo, ClaveHash, Sal)
VALUES (3, 3, N'sebastian.vargas@uh.ac.cr', HASHBYTES('SHA2_256', @sal + N'Vargas2026*'), @sal);

SET @sal = LEFT(REPLACE(CONVERT(NVARCHAR(36), NEWID()), N'-', N''), 32);
INSERT INTO dbo.Usuario (IdPersona, IdRol, Correo, ClaveHash, Sal)
VALUES (4, 3, N'alison.brenes@uh.ac.cr', HASHBYTES('SHA2_256', @sal + N'Brenes2026*'), @sal);

SET @sal = LEFT(REPLACE(CONVERT(NVARCHAR(36), NEWID()), N'-', N''), 32);
INSERT INTO dbo.Usuario (IdPersona, IdRol, Correo, ClaveHash, Sal)
VALUES (5, 3, N'keilor.jimenez@uh.ac.cr', HASHBYTES('SHA2_256', @sal + N'Jimenez2026*'), @sal);

SET @sal = LEFT(REPLACE(CONVERT(NVARCHAR(36), NEWID()), N'-', N''), 32);
INSERT INTO dbo.Usuario (IdPersona, IdRol, Correo, ClaveHash, Sal)
VALUES (6, 3, N'sebastian.sibaja@uh.ac.cr', HASHBYTES('SHA2_256', @sal + N'Sibaja2026*'), @sal);
GO

/* ==================================================================
   BANCO DE PREGUNTAS
   20 preguntas por materia. Cada pregunta se guarda y enseguida sus
   opciones; la que tiene un 1 al final es la correcta. Algunas son de
   verdadero o falso (2 opciones) y otras de 4, a propósito.
   ================================================================== */

DECLARE @m INT, @p INT;

-- Preguntas de C#
SET @m = (SELECT IdMateria FROM dbo.Materia WHERE Nombre = N'C#');

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Qué tipo de dato se usa para guardar números enteros?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'int', 1), (@p, N'string', 0), (@p, N'bool', 0), (@p, N'char', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Qué palabra clave se usa para crear un objeto nuevo?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'class', 0), (@p, N'new', 1), (@p, N'void', 0), (@p, N'return', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Qué ciclo se ejecuta al menos una vez aunque la condición sea falsa?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'for', 0), (@p, N'while', 0), (@p, N'do-while', 1), (@p, N'foreach', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Qué operador compara si dos valores son iguales?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'=', 0), (@p, N'!=', 0), (@p, N'=>', 0), (@p, N'==', 1);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Cuál es el índice del primer elemento de un arreglo?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'0', 1), (@p, N'1', 0), (@p, N'-1', 0), (@p, N'Depende del tamaño del arreglo', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Qué modificador permite usar un miembro solo dentro de su propia clase?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'public', 0), (@p, N'private', 1), (@p, N'protected', 0), (@p, N'internal', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Qué instrucción convierte el texto "25" en un número entero?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'int.Parse("25")', 1), (@p, N'"25".ToInt()', 0), (@p, N'Convert.ToString("25")', 0), (@p, N'(int)"25"', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'C# distingue entre mayúsculas y minúsculas: "Nombre" y "nombre" son variables distintas.');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Verdadero', 1), (@p, N'Falso', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Qué palabra clave indica que un método no devuelve ningún valor?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'null', 0), (@p, N'static', 0), (@p, N'void', 1), (@p, N'empty', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Qué propiedad devuelve la cantidad de elementos de una List<T>?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Length', 0), (@p, N'Count', 1), (@p, N'Size', 0), (@p, N'Total', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Qué bloque se ejecuta siempre, ocurra o no una excepción?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'try', 0), (@p, N'catch', 0), (@p, N'finally', 1), (@p, N'else', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'Si a y b son int, con a = 7 y b = 2, ¿cuánto vale a / b?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'3.5', 0), (@p, N'3', 1), (@p, N'4', 0), (@p, N'Da error de compilación', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Cuándo es verdadera la expresión (A && B)?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Cuando A o B es verdadera', 0), (@p, N'Solo cuando A y B son verdaderas', 1), (@p, N'Cuando A es falsa', 0), (@p, N'Siempre', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Cómo se indica que la clase Hijo hereda de la clase Padre?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'class Hijo extends Padre', 0), (@p, N'class Hijo inherits Padre', 0), (@p, N'class Hijo : Padre', 1), (@p, N'class Hijo -> Padre', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'Una constante declarada con const puede cambiar su valor mientras el programa se ejecuta.');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Verdadero', 0), (@p, N'Falso', 1);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Qué tipo de dato guarda verdadero o falso?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'int', 0), (@p, N'string', 0), (@p, N'double', 0), (@p, N'bool', 1);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'En ASP.NET Web Forms, ¿qué propiedad indica que la página se cargó por un clic (postback) y no por primera vez?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'IsPostBack', 1), (@p, N'IsReload', 0), (@p, N'PostBack', 0), (@p, N'IsLoaded', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Qué objeto de ASP.NET guarda datos de un usuario entre páginas mientras dura su visita?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'ViewState', 0), (@p, N'Session', 1), (@p, N'Request', 0), (@p, N'Application', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Qué clase se usa en C# para ejecutar un procedimiento almacenado?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'SqlConnection', 0), (@p, N'DataTable', 0), (@p, N'SqlCommand', 1), (@p, N'SqlString', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Por qué se usan parámetros en lugar de concatenar texto en una consulta SQL?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Para evitar la inyección SQL', 1), (@p, N'Para que la consulta sea más corta', 0), (@p, N'Para no necesitar conexión', 0), (@p, N'Para que el texto quede en mayúsculas', 0);

-- Preguntas de Física
SET @m = (SELECT IdMateria FROM dbo.Materia WHERE Nombre = N'Física');

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Cuál es la unidad de fuerza en el Sistema Internacional?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Newton', 1), (@p, N'Joule', 0), (@p, N'Watt', 0), (@p, N'Pascal', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Cuál es la unidad de energía en el Sistema Internacional?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Newton', 0), (@p, N'Joule', 1), (@p, N'Watt', 0), (@p, N'Voltio', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Qué fórmula expresa la segunda ley de Newton?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'E = m · c²', 0), (@p, N'V = I · R', 0), (@p, N'F = m · a', 1), (@p, N'p = m · v', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Cuál es el valor aproximado de la aceleración de la gravedad en la superficie de la Tierra?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'1,6 m/s²', 0), (@p, N'3,0 m/s²', 0), (@p, N'98 m/s²', 0), (@p, N'9,8 m/s²', 1);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Cuál es la velocidad aproximada de la luz en el vacío?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'300 000 km/s', 1), (@p, N'300 000 m/s', 0), (@p, N'340 m/s', 0), (@p, N'30 000 km/s', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'Un auto recorre 100 km en 2 horas. ¿Cuál es su velocidad media?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'200 km/h', 0), (@p, N'50 km/h', 1), (@p, N'100 km/h', 0), (@p, N'25 km/h', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Cuál es la unidad de potencia en el Sistema Internacional?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Joule', 0), (@p, N'Newton', 0), (@p, N'Watt', 1), (@p, N'Amperio', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Cómo se escribe la ley de Ohm?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'V = I / R', 0), (@p, N'V = R / I', 0), (@p, N'V = I + R', 0), (@p, N'V = I · R', 1);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'La masa de un objeto cambia si se lleva a la Luna.');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Verdadero', 0), (@p, N'Falso', 1);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Cuál de estas magnitudes es vectorial?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Velocidad', 1), (@p, N'Masa', 0), (@p, N'Temperatura', 0), (@p, N'Tiempo', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Cuál es la fórmula de la energía cinética?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'E = m · g · h', 0), (@p, N'E = ½ · m · v²', 1), (@p, N'E = m · v', 0), (@p, N'E = ½ · m · v', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Qué energía tiene un objeto por estar a cierta altura?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Cinética', 0), (@p, N'Térmica', 0), (@p, N'Potencial gravitatoria', 1), (@p, N'Nuclear', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Qué dice la tercera ley de Newton?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'A toda acción le corresponde una reacción igual y opuesta', 1), (@p, N'La fuerza es igual a la masa por la aceleración', 0), (@p, N'Un cuerpo en reposo sigue en reposo si no actúa una fuerza', 0), (@p, N'La energía no se crea ni se destruye', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'El sonido puede viajar en el vacío.');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Verdadero', 0), (@p, N'Falso', 1);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Cuál es la unidad de presión en el Sistema Internacional?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Bar', 0), (@p, N'Atmósfera', 0), (@p, N'Newton', 0), (@p, N'Pascal', 1);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿A qué temperatura hierve el agua a nivel del mar?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'0 °C', 0), (@p, N'100 °C', 1), (@p, N'90 °C', 0), (@p, N'212 °C', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Cómo se calcula la densidad?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Masa / volumen', 1), (@p, N'Masa · volumen', 0), (@p, N'Volumen / masa', 0), (@p, N'Masa + volumen', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'Un objeto de 2 kg acelera a 3 m/s². ¿Qué fuerza neta actúa sobre él?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'1,5 N', 0), (@p, N'5 N', 0), (@p, N'6 N', 1), (@p, N'0,67 N', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Qué partícula tiene carga eléctrica negativa?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Protón', 0), (@p, N'Neutrón', 0), (@p, N'Electrón', 1), (@p, N'Fotón', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Con qué nombre se conoce la primera ley de Newton?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Ley de inercia', 1), (@p, N'Ley de acción y reacción', 0), (@p, N'Ley de gravitación universal', 0), (@p, N'Ley de Ohm', 0);

-- Preguntas de Historia
SET @m = (SELECT IdMateria FROM dbo.Materia WHERE Nombre = N'Historia');

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿En qué año llegó Cristóbal Colón a América por primera vez?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'1492', 1), (@p, N'1502', 0), (@p, N'1453', 0), (@p, N'1519', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿En qué fecha se firmó el Acta de Independencia de Centroamérica, que incluye a Costa Rica?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'15 de setiembre de 1810', 0), (@p, N'15 de setiembre de 1821', 1), (@p, N'4 de julio de 1776', 0), (@p, N'12 de octubre de 1821', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿En qué año declaró José Figueres Ferrer abolido el ejército de Costa Rica?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'1921', 0), (@p, N'1856', 0), (@p, N'1948', 1), (@p, N'1970', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Contra quién luchó Costa Rica en la Campaña Nacional de 1856-1857?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'España', 0), (@p, N'Los filibusteros de William Walker', 1), (@p, N'Panamá', 0), (@p, N'México', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿En qué batalla murió Juan Santamaría, héroe nacional de Costa Rica?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Batalla de Santa Rosa', 0), (@p, N'Batalla de Ayacucho', 0), (@p, N'Batalla de Waterloo', 0), (@p, N'Segunda batalla de Rivas (1856)', 1);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿En qué año terminó la Segunda Guerra Mundial?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'1918', 0), (@p, N'1939', 0), (@p, N'1945', 1), (@p, N'1950', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿En qué año comenzó la Primera Guerra Mundial?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'1914', 1), (@p, N'1939', 0), (@p, N'1905', 0), (@p, N'1918', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿En qué año comenzó la Revolución Francesa?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'1776', 0), (@p, N'1789', 1), (@p, N'1815', 0), (@p, N'1848', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿En qué año cayó el Muro de Berlín?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'1961', 0), (@p, N'1975', 0), (@p, N'1991', 0), (@p, N'1989', 1);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Qué civilización construyó Machu Picchu?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Maya', 0), (@p, N'Inca', 1), (@p, N'Azteca', 0), (@p, N'Olmeca', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Quién fue la primera persona en caminar sobre la Luna?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Yuri Gagarin', 0), (@p, N'Buzz Aldrin', 0), (@p, N'Neil Armstrong', 1), (@p, N'John Glenn', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Quién desarrolló la imprenta de tipos móviles en Europa?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Johannes Gutenberg', 1), (@p, N'Leonardo da Vinci', 0), (@p, N'Galileo Galilei', 0), (@p, N'Isaac Newton', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Entre qué países fue principalmente la Guerra Fría?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Alemania y Francia', 0), (@p, N'China y Japón', 0), (@p, N'Estados Unidos y la Unión Soviética', 1), (@p, N'Reino Unido y España', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'Simón Bolívar participó en la independencia de varios países de Sudamérica.');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Verdadero', 1), (@p, N'Falso', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Qué pueblo tenía su capital en Tenochtitlan?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Los incas', 0), (@p, N'Los mayas', 0), (@p, N'Los romanos', 0), (@p, N'Los mexicas (aztecas)', 1);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿En qué año se firmó la Declaración de Independencia de Estados Unidos?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'1776', 1), (@p, N'1789', 0), (@p, N'1812', 0), (@p, N'1865', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'La Constitución de Costa Rica de 1869 declaró la educación primaria gratuita y obligatoria.');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Verdadero', 1), (@p, N'Falso', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿Qué país envió por primera vez a un ser humano al espacio?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Estados Unidos', 0), (@p, N'La Unión Soviética', 1), (@p, N'China', 0), (@p, N'Francia', 0);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'¿En qué país comenzó la Revolución Industrial?');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Estados Unidos', 0), (@p, N'Japón', 0), (@p, N'Rusia', 0), (@p, N'Gran Bretaña', 1);

INSERT INTO dbo.Pregunta (IdMateria, Descripcion) VALUES (@m, N'Cristóbal Colón llegó a las costas de Costa Rica en 1502, durante su cuarto viaje.');
SET @p = SCOPE_IDENTITY();
INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta) VALUES (@p, N'Verdadero', 1), (@p, N'Falso', 0);
GO

-- Revisión final: al terminar deben aparecer dos tablas abajo, una con 20 preguntas
-- por materia y otra con los 6 usuarios. Si se ven así, todo quedó bien.
SELECT m.Nombre AS Materia, COUNT(p.IdPregunta) AS Preguntas
FROM dbo.Materia m
LEFT JOIN dbo.Pregunta p ON p.IdMateria = m.IdMateria
GROUP BY m.Nombre;

SELECT u.Correo, r.Nombre AS Rol
FROM dbo.Usuario u
INNER JOIN dbo.Roles r ON r.IdRol = u.IdRol;
GO
