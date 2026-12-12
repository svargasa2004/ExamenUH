# Informe de hallazgos - ExamenUH

Revisión del código base entregado en clase (commit inicial del repositorio), hecha antes de programar. Para cada problema se indica dónde está, por qué es un problema y cómo se corrigió en la versión entregada.

## 1. Estado del examen guardado en variables static

**Dónde:** CapaLogica/Examen_logica.cs (Listapreguntas), CapaDatos/cls_pregunta.cs (indicePregunta), CapaDatos/cls_respuesta.cs (puntobtenidos).

**Por qué es un problema:** Un campo static vive una sola vez para toda la aplicación web, no por usuario. Si dos personas hacen el examen al mismo tiempo comparten la misma pregunta actual y la misma nota, y los valores nunca se reinician hasta que se apaga el servidor.

**Cómo se corrigió:** Se eliminaron todos los static. El progreso se guarda en la base (tablas Intento e IntentoDetalle); en Session solo queda el id del intento y la pregunta que se ve está en el ViewState de la página.

## 2. La lista de preguntas se duplica en cada carga

**Dónde:** Examen_logica.ObtenerPreguntas().

**Por qué es un problema:** El método agrega filas a la lista static sin vaciarla. Cada vez que se abre Examen.aspx la lista crece (8, 16, 24 preguntas...), y el examen se vuelve más largo.

**Cómo se corrigió:** Cada consulta crea una lista nueva. Además, las preguntas de un examen se copian una sola vez a IntentoDetalle al iniciarlo (sp_Intento_Iniciar).

## 3. La nota se puede inflar desde el navegador

**Dónde:** CapaPresentacion/Examen.aspx.cs, btnSiguiente_Click.

**Por qué es un problema:** Cada clic en Siguiente suma 1 si la opción es correcta. Volver con Anterior y pasar otra vez, o reenviar el formulario, suma de nuevo la misma pregunta. La nota no tiene límite.

**Cómo se corrigió:** Ya no se suma nada mientras se responde: cada respuesta reemplaza la anterior en IntentoDetalle. Al finalizar, ExamenLogica.Finalizar cuenta los aciertos con lo que está en la base y sp_Intento_Finalizar solo permite calificar un intento una vez (Finalizado = 0).

## 4. El procedimiento almacenado se ejecuta dos veces

**Dónde:** Examen_logica.ObtenerPreguntas() y ObtenerRespuestas().

**Por qué es un problema:** Se llama a cmd.ExecuteNonQuery() y luego a cmd.ExecuteReader() con el mismo comando: la consulta viaja dos veces a la base y el primer resultado se descarta.

**Cómo se corrigió:** Toda la ejecución pasa por CapaDatos/DBconn.cs, que llama una sola vez a ExecuteReader, ExecuteNonQuery o ExecuteScalar según el caso.

## 5. Lectura de columnas por posición

**Dónde:** Examen_logica.ObtenerRespuestas(): reader.GetString(4), GetBoolean(5), GetInt32(2).

**Por qué es un problema:** Si alguien cambia el orden de las columnas del SELECT, el programa lee el dato equivocado o se cae con un error de conversión. No se entiende qué columna es cuál.

**Cómo se corrigió:** Las clases de CapaDatos leen cada columna por su nombre (fila["Descripcion"]) y los procedimientos devuelven columnas con nombres explícitos.

## 6. Errores de base de datos ocultos

**Dónde:** Examen_logica.cs: catch (SqlException ex) { return lista; }.

**Por qué es un problema:** Si la conexión falla se devuelve una lista vacía sin avisar. Después la página hace preguntas[0] y se cae con un error que no tiene nada que ver con la causa real.

**Cómo se corrigió:** DBconn traduce solo los errores esperados (THROW 50001 de nuestros procedimientos, llave foránea, valor repetido) a ExcepcionDatos con un mensaje claro; los demás se dejan ver. La lógica devuelve el mensaje y la página lo muestra.

## 7. La página asume que hay 2 o 4 opciones

**Dónde:** Examen.aspx (RadioButton1 a RadioButton4) y Examen.aspx.cs (if respuestas.Count <= 2 ... else ...).

**Por qué es un problema:** Una pregunta con 3 opciones lanza IndexOutOfRangeException al leer respuestas[3]; una con 5 o más pierde las opciones sobrantes.

**Cómo se corrigió:** Se usa un RadioButtonList que se llena con un foreach sobre las opciones que existan. El banco incluye preguntas de 2 y de 4 opciones para probarlo.

## 8. Las capas existían solo de nombre

**Dónde:** DBconn.cs estaba en CapaLogica; las clases de CapaDatos eran entidades; la calificación estaba en Examen.aspx.cs.

**Por qué es un problema:** La presentación calculaba la nota y la lógica abría conexiones, así que ninguna capa tenía una responsabilidad clara y un cambio en la base obligaba a tocar varias capas.

**Cómo se corrigió:** Nueva organización: Entidades (clases que representan tablas), CapaDatos (único lugar con SQL), CapaLogica (validar, calificar, permisos) y CapaPresentacion (páginas). Cada capa solo llama a la inferior; el diagrama está en el README.

## 9. La respuesta elegida no se recuerda

**Dónde:** Examen.aspx.cs, btnSiguiente_Click y btnanterior_Click.

**Por qué es un problema:** Al volver con Anterior la pregunta aparece sin marcar (o con la marca de otra pregunta, porque los RadioButton nunca se desmarcan), así que el estudiante no puede revisar ni corregir lo que respondió.

**Cómo se corrigió:** Cada respuesta se guarda en IntentoDetalle.IdRespuesta. Al mostrar una pregunta se marca la opción guardada y el estudiante puede cambiarla.

## 10. El botón Finalizar aparece en el momento equivocado

**Dónde:** Examen.aspx.cs: el cambio de texto a "Finalizar" está dentro del else de las preguntas de 2 opciones y se revisa antes de avanzar el índice.

**Por qué es un problema:** Si la última pregunta tiene 4 opciones el botón nunca dice Finalizar; en otros casos cambia una pregunta antes de tiempo.

**Cómo se corrigió:** MostrarPregunta decide el texto con una sola regla: si es la última pregunta, el botón dice Finalizar y pide confirmación.

## 11. Nota sin escala, sin guardar y sin control de acceso

**Dónde:** Notafinal.aspx.cs muestra cls_respuesta.puntobtenidos.

**Por qué es un problema:** Muestra puntos sueltos (no una nota de 0 a 100), no queda registrada en ningún lado y cualquiera puede abrir la página, incluso sin haber hecho el examen. Tampoco existía login.

**Cómo se corrigió:** La nota se calcula en ExamenLogica (0 a 100, 70 para aprobar) y se guarda en Intento. Notafinal.aspx?id= muestra nota, estado, aciertos y cuáles falló, y solo la ve el dueño, un profesor o el administrador. Todas las páginas internas exigen sesión.

## 12. Cadena de conexión atada a una sola computadora

**Dónde:** Web.config: Data Source=CURLING\SQLEXPRESS.

**Por qué es un problema:** El proyecto solo corre en la máquina del docente; en cualquier otra falla al conectar.

**Cómo se corrigió:** Se usa Data Source=.\SQLEXPRESS (el punto significa la computadora local) y la base se llama ExamenDB, igual que el script.

## 13. No había base de datos ni forma de registrar un intento

**Dónde:** El repositorio no incluía script; los procedimientos sp_consultapreguntas y sp_pregunta no existían.

**Por qué es un problema:** Sin script nadie puede levantar el proyecto, y el diseño original no permite saber quién hizo el examen, cuándo, qué respondió ni qué nota sacó.

**Cómo se corrigió:** ExamenDB.sql crea todo de cero: usuarios con roles, personas, materias, preguntas, respuestas, Intento e IntentoDetalle, todos los procedimientos almacenados con parámetros y 20 preguntas por materia.

## 14. El sitio no tenía página de inicio

**Dónde:** Raíz del proyecto ExamenUH.

**Por qué es un problema:** Al ejecutar desde Visual Studio se abre la raíz del sitio y IIS responde HTTP 403.14 porque no hay documento predeterminado.

**Cómo se corrigió:** Se agregó Default.aspx, que redirige al login.
