using System;
using System.Collections.Generic;
using ExamenUH.CapaDatos;
using ExamenUH.Entidades;

namespace ExamenUH.CapaLogica
{
    // Reglas del examen: empezar, guardar respuestas, calificar y quién puede ver qué.
    public static class ExamenLogica
    {
        public const decimal NotaMinima = 70;

        // Crea un intento nuevo. Si sale bien, idIntento trae el id y devuelve "".
        public static string Iniciar(int idUsuario, int idMateria, out int idIntento)
        {
            idIntento = 0;
            if (idMateria == 0) return "Seleccione una materia.";
            try
            {
                idIntento = IntentoDatos.Iniciar(idUsuario, idMateria);
                return "";
            }
            catch (ExcepcionDatos ex)
            {
                return ex.Message;
            }
        }

        // Solo devuelve preguntas si el intento es de ese usuario.
        public static List<cls_intento_pregunta> ObtenerPreguntas(int idIntento, int idUsuario)
        {
            return IntentoDatos.Preguntas(idIntento, idUsuario);
        }

        public static List<cls_respuesta> ObtenerOpciones(int idPregunta)
        {
            return RespuestaDatos.ListarPorPregunta(idPregunta);
        }

        public static string GuardarRespuesta(int idIntento, int idUsuario, int idPregunta, int idRespuesta)
        {
            if (idRespuesta == 0) return "Seleccione una respuesta.";
            try
            {
                IntentoDatos.GuardarRespuesta(idIntento, idUsuario, idPregunta, idRespuesta);
                return "";
            }
            catch (ExcepcionDatos ex)
            {
                return ex.Message;
            }
        }

        // Calcula la nota con lo que está guardado en la base (no con lo que diga
        // la página) y la guarda. Una pregunta sin responder cuenta como incorrecta.
        public static string Finalizar(int idIntento, int idUsuario)
        {
            List<cls_detalle_resultado> detalle = IntentoDatos.Detalle(idIntento);
            if (detalle.Count == 0) return "El examen no tiene preguntas.";

            int aciertos = 0;
            foreach (cls_detalle_resultado fila in detalle)
            {
                if (fila.EsCorrecta) aciertos++;
            }

            decimal nota = CalcularNota(aciertos, detalle.Count);
            bool aprobado = nota >= NotaMinima;

            try
            {
                IntentoDatos.Finalizar(idIntento, idUsuario, aciertos, nota, aprobado);
                return "";
            }
            catch (ExcepcionDatos ex)
            {
                return ex.Message;
            }
        }

        // Escala de 0 a 100, redondeada a dos decimales.
        public static decimal CalcularNota(int aciertos, int total)
        {
            if (total == 0) return 0;
            return Math.Round(aciertos * 100m / total, 2);
        }

        // Un alumno solo puede ver sus propios intentos; profesor y administrador ven todos.
        public static cls_intento ObtenerIntento(int idIntento, cls_usuario usuarioActual)
        {
            cls_intento intento = IntentoDatos.Obtener(idIntento);
            if (intento == null) return null;
            if (!PuedeVerTodo(usuarioActual) && intento.IdUsuario != usuarioActual.IdUsuario) return null;
            return intento;
        }

        public static List<cls_detalle_resultado> ObtenerDetalle(int idIntento)
        {
            return IntentoDatos.Detalle(idIntento);
        }

        public static List<cls_intento> Historial(cls_usuario usuarioActual)
        {
            if (PuedeVerTodo(usuarioActual)) return IntentoDatos.Listar(0);
            return IntentoDatos.Listar(usuarioActual.IdUsuario);
        }

        public static bool PuedeVerTodo(cls_usuario usuario)
        {
            return usuario.IdRol == RolesSistema.Administrador || usuario.IdRol == RolesSistema.Profesor;
        }
    }
}
