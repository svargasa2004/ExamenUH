# Fallas y faltantes del proyecto original

Comparación entre el código base que se recibió en clase y lo que pide el enunciado.
Para el detalle técnico de cada error, vea `Hallazgos.pdf`.

| # | Qué fallaba o faltaba en el original | Requisito | Qué se hizo |
|---|--------------------------------------|-----------|-------------|
| 1 | **No había login, usuarios ni roles.** Cualquiera abría cualquier página y no existía la tabla Usuario. | R4 | Login contra la tabla Usuario con clave en hash SHA-256 + sal, roles Alumno / Profesor / Administrador, páginas protegidas por sesión y rol, cierre de sesión y mensajes que no revelan si falló el correo o la clave. |
| 2 | **No había base de datos ni script.** Tampoco se podía registrar quién hizo el examen, cuándo, qué respondió ni qué nota sacó. | R2 | `ExamenDB.sql` crea todo de cero en un servidor limpio, con las tablas Intento e IntentoDetalle, todos los accesos por procedimientos almacenados con parámetros y 20 preguntas por materia. |
| 3 | **La nota estaba en variables `static`.** Se compartía entre todos los usuarios, no se reiniciaba y se podía inflar volviendo atrás o repitiendo clics. | R6 | La nota la calcula la capa lógica una sola vez al final, con las respuestas guardadas en la base, y queda registrada en el intento. Cada usuario tiene su propio intento. |
| 4 | **Las respuestas no se guardaban.** Al volver con "Anterior" la opción no aparecía marcada y no se podía cambiar. | R6 | Cada respuesta se guarda en IntentoDetalle y se vuelve a marcar al regresar a esa pregunta. Se puede cambiar hasta finalizar. |
| 5 | **La página asumía 2 o 4 opciones** con cuatro RadioButton fijos. Una pregunta de 3 o 5 opciones fallaba. | R6 | Un RadioButtonList se llena con todas las opciones que tenga la pregunta. |
| 6 | **Las capas eran solo de nombre.** La presentación calculaba la nota, la conexión estaba en la capa lógica y las "clases de datos" eran entidades. | R3 | Separación en Presentación, Lógica, Datos y Entidades. Cada capa solo llama a la inferior, y el diagrama está en el README. |
| 7 | **No existía ningún CRUD.** | R5 | CRUD completo de Roles, Tipo, Persona, Usuario y Pregunta con sus Respuestas en la misma pantalla, con validaciones (obligatorios, correo único, una sola correcta, no borrar datos en uso) y acceso solo para el administrador. |
| 8 | **Faltaban la interfaz y la consulta de resultados.** No había MasterPage, CSS ni historial, y la nota final eran puntos sueltos sin escala ni detalle. | R6, R7 | MasterPage con menú según el rol, hoja de estilos externa que se adapta al celular, página de resultado con nota de 0 a 100, aprobado o reprobado, aciertos y preguntas falladas, e historial de intentos (propios para el alumno, de todos para profesor y administrador). |
