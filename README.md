# ExamenUH

Plataforma de exámenes en ASP.NET Web Forms (.NET Framework 4.7.2) con SQL Server.
Un usuario inicia sesión, elige la materia, hace el examen y su nota queda guardada.

## Cómo ejecutar

1. Abra `BaseDatos/ExamenDB.sql` en SQL Server Management Studio y ejecútelo completo (F5).
   Crea la base `ExamenDB` desde cero, con usuarios de prueba y 20 preguntas por materia.
2. Revise la cadena de conexión en `ExamenUH/Web.config`. Por defecto usa `Data Source=.\SQLEXPRESS`.
   Si su servidor tiene otro nombre (el que aparece al conectarse en SSMS), cámbielo ahí.
3. Abra `ExamenUH.slnx` en Visual Studio y ejecute con F5. El sitio abre en la pantalla de login.

### Usuarios de prueba

| Rol           | Nombre                     | Correo                        | Clave                            |
|---------------|----------------------------|-------------------------------|----------------------------------|
| Administrador | Administrador              | admin@uh.ac.cr                | UniversidadHispanoamericana2026* |
| Profesor      | Alexander Benjamin         | alexander.benjamin@uh.ac.cr   | Benjamin2026*                    |
| Alumno        | Sebastian Vargas Alvarado  | sebastian.vargas@uh.ac.cr     | Vargas2026*                      |
| Alumno        | Alison Mariana Brenes Mora | alison.brenes@uh.ac.cr        | Brenes2026*                      |
| Alumno        | Keilor Jiménez García      | keilor.jimenez@uh.ac.cr       | Jimenez2026*                     |
| Alumno        | Sebastian Sibaja Fonseca   | sebastian.sibaja@uh.ac.cr     | Sibaja2026*                      |

Cada usuario tiene su propia clave. Con dos alumnos se puede probar que dos personas hacen el
examen al mismo tiempo sin afectarse (por ejemplo, uno en Chrome y otro en una ventana de incógnito).

## Documentos

- `Documentos/Fallas_y_faltantes.md`: las 8 fallas y faltantes principales del proyecto original
  frente a lo que pide el enunciado, y qué se hizo con cada una.
- `Documentos/Hallazgos.pdf`: informe de hallazgos (R1). Dice dónde está cada problema del código base,
  por qué es un problema y cómo se corrigió.

## Variante asignada

- Inicio de sesión con tres roles guardados en la base: **Alumno**, **Profesor** y **Administrador**.
- Al cerrar sesión se vuelve al login, y el botón **Atrás** del navegador no muestra páginas internas:
  pide iniciar sesión otra vez.
- Al terminar el examen se muestra la nota, si aprobó, los aciertos y cuáles preguntas falló.
- El alumno elige la materia del examen: **C#**, **Física** o **Historia**.

Qué puede hacer cada rol:

| Rol           | Hacer examen | Ver notas          | CRUD |
|---------------|--------------|--------------------|------|
| Alumno        | Sí           | Solo las suyas     | No   |
| Profesor      | No           | De todos           | No   |
| Administrador | No           | De todos           | Sí   |

## Diagrama de capas

```mermaid
flowchart TD
    P["CapaPresentacion<br/>páginas .aspx, Site.Master, Estilos.css"] --> L["CapaLogica<br/>validar, calificar, permisos, hash de claves"]
    L --> D["CapaDatos<br/>DBconn y clases *Datos (solo procedimientos almacenados)"]
    D --> BD[("SQL Server<br/>ExamenDB")]
    E["Entidades<br/>cls_usuario, cls_pregunta, cls_intento..."]
    P -.usa.-> E
    L -.usa.-> E
    D -.usa.-> E
```

Versión en texto:

```
CapaPresentacion  ->  CapaLogica  ->  CapaDatos  ->  SQL Server (ExamenDB)
        \                 |               /
         \______ Entidades (clases que representan tablas) ______/
```

- **Presentación** solo muestra datos y recoge lo que el usuario escribe. No abre conexiones ni calcula notas.
- **Lógica** decide: valida campos, calcula la nota, decide si aprueba y quién puede ver qué.
- **Datos** es el único lugar que habla con SQL Server, siempre con procedimientos almacenados y parámetros.
- **Entidades** son clases sencillas con las propiedades de cada tabla. Las usan las tres capas para
  pasarse información, por eso están en su propia carpeta y no dentro de una capa.

Ninguna página usa `CapaDatos`: la presentación solo conoce a la lógica, y la lógica solo conoce a los datos.

### Estructura de carpetas

```
BaseDatos/ExamenDB.sql          Script completo de la base
Documentos/Hallazgos.pdf        Informe de hallazgos (R1)
ExamenUH/
  Entidades/                    cls_*.cs
  CapaDatos/                    DBconn.cs, ExcepcionDatos.cs, *Datos.cs
  CapaLogica/                   *Logica.cs, Seguridad.cs, RolesSistema.cs, Validar.cs
  CapaPresentacion/             Site.Master, PaginaBase.cs, Login, Inicio, Examen, Notafinal, Historial
  CapaPresentacion/Admin/       CRUD: Roles, Tipos, Personas, Usuarios, Preguntas, PreguntaEditar
  Default.aspx                  Redirige al login
```

## Recorrido de un clic en "Siguiente"

1. `Examen.aspx.cs → btnSiguiente_Click` lee la opción marcada en el `RadioButtonList`.
2. Llama a `ExamenLogica.GuardarRespuesta(idIntento, idUsuario, idPregunta, idRespuesta)`.
3. La lógica valida que haya una opción y llama a `IntentoDatos.GuardarRespuesta`.
4. `IntentoDatos` arma los `SqlParameter` y llama a `DBconn.Ejecutar("sp_Intento_GuardarRespuesta", ...)`.
5. El procedimiento revisa que el intento sea de ese usuario, que no esté terminado y que la respuesta
   sea de esa pregunta. Después actualiza `IntentoDetalle.IdRespuesta`.
6. Si algo falla, el `THROW 50001` vuelve como `ExcepcionDatos`, la lógica devuelve el mensaje y la página lo muestra.
7. Si todo sale bien, la página sube el índice y vuelve a pedir las preguntas para mostrar la siguiente,
   con su opción marcada si ya se había respondido.
8. En la última pregunta, `ExamenLogica.Finalizar` cuenta los aciertos guardados en la base, calcula la
   nota de 0 a 100 y la guarda con `sp_Intento_Finalizar`.

## Cinco decisiones de diseño

1. **Las respuestas se guardan en la base en cada clic, no en memoria.**
   El código original sumaba puntos en una variable `static`, compartida por todos y fácil de inflar.
   Ahora cada respuesta reemplaza la anterior en `IntentoDetalle`, y la nota se calcula una sola vez al
   final con lo que está en la base. Por eso repetir clics o reenviar el formulario no da puntos de más,
   y dos alumnos al mismo tiempo no se afectan.

2. **La pregunta que se ve se guarda en el ViewState de la página y el intento en Session.**
   Session solo guarda el id del intento, que es propio de cada usuario. El número de pregunta va en el
   ViewState porque pertenece a lo que la página está mostrando: si el usuario usa "Atrás" en el navegador,
   el índice sigue coincidiendo con la pregunta en pantalla.

3. **Claves con hash SHA-256 y sal.**
   Nunca se guarda la clave. Se guarda el hash de (sal + clave), y la sal es distinta para cada usuario,
   así dos personas con la misma clave tienen hashes diferentes. El login responde lo mismo si falla el
   correo o la clave, para no revelar qué correos existen. *Limitación:* SHA-256 es rápido; en un
   sistema real convendría PBKDF2 o bcrypt. Se eligió SHA-256 porque SQL Server también lo puede
   calcular (`HASHBYTES`), y eso permite crear los usuarios de prueba desde el script.

4. **Las reglas importantes se cumplen también en la base, no solo en C#.**
   Un índice único filtrado impide dos respuestas correctas en la misma pregunta, y los procedimientos
   impiden borrar datos en uso (un rol con usuarios, una pregunta que ya salió en un examen, etc.) con
   un mensaje claro. Si alguien se salta la página, la base sigue protegiendo los datos.

5. **Una clase base (`PaginaBase`) protege todas las páginas.**
   Cada página interna hereda de `PaginaBase` (o `PaginaAdmin`), que revisa la sesión y el rol antes de
   cargar y le dice al navegador que no guarde la página en caché. Así no se puede olvidar la protección
   en una página nueva, y el botón "Atrás" después de cerrar sesión termina en el login.

## Validaciones de los CRUD

- Campos obligatorios y largo máximo en todos los formularios (`CapaLogica/Validar.cs`).
- Correo único y con formato válido; identificación única por persona.
- Una sola respuesta correcta por pregunta: al marcar una, las demás se desmarcan solas.
- Una pregunta solo sale en los exámenes si tiene al menos 2 opciones y exactamente 1 correcta.
- No se borran datos en uso: el sistema explica por qué (por ejemplo, un usuario con exámenes se
  puede desactivar, pero no eliminar).
- El administrador no puede eliminarse, desactivarse ni quitarse el rol a sí mismo.
- Los roles Administrador, Profesor y Alumno no se pueden cambiar porque el sistema los usa para los permisos.
