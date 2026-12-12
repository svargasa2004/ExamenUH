using System;
using System.Collections.Generic;
using ExamenUH.CapaDatos;
using ExamenUH.Entidades;

namespace ExamenUH.CapaLogica
{
    // Pregunta y sus opciones se manejan juntas (maestro-detalle).
    public static class PreguntaLogica
    {
        public static List<cls_pregunta> Listar(int idMateria)
        {
            return PreguntaDatos.Listar(idMateria);
        }

        public static cls_pregunta Obtener(int idPregunta)
        {
            return PreguntaDatos.Obtener(idPregunta);
        }

        // Si es nueva, al terminar pregunta.IdPregunta queda con el id creado.
        public static string Guardar(cls_pregunta pregunta)
        {
            if (pregunta.IdMateria == 0) return "Seleccione la materia.";
            string error = Validar.Texto(pregunta.Descripcion, "Pregunta", 500);
            if (error != "") return error;

            pregunta.Descripcion = pregunta.Descripcion.Trim();
            try
            {
                if (pregunta.IdPregunta == 0)
                    pregunta.IdPregunta = PreguntaDatos.Insertar(pregunta);
                else
                    PreguntaDatos.Actualizar(pregunta);
                return "";
            }
            catch (ExcepcionDatos ex)
            {
                return ex.Message;
            }
        }

        // Si la pregunta nunca salió en un examen, se borra junto con sus opciones.
        public static string Eliminar(int idPregunta)
        {
            try
            {
                PreguntaDatos.Eliminar(idPregunta);
                return "";
            }
            catch (ExcepcionDatos ex)
            {
                return ex.Message;
            }
        }

        public static List<cls_respuesta> ListarOpciones(int idPregunta)
        {
            return RespuestaDatos.ListarPorPregunta(idPregunta);
        }

        // Si la opción se marca como correcta, la base desmarca las demás.
        public static string GuardarOpcion(cls_respuesta opcion)
        {
            if (opcion.IdPregunta == 0) return "Primero guarde la pregunta.";
            string error = Validar.Texto(opcion.Descripcion, "Opción", 300);
            if (error != "") return error;

            opcion.Descripcion = opcion.Descripcion.Trim();
            try
            {
                if (opcion.IdRespuesta == 0) RespuestaDatos.Insertar(opcion);
                else RespuestaDatos.Actualizar(opcion);
                return "";
            }
            catch (ExcepcionDatos ex)
            {
                return ex.Message;
            }
        }

        public static string EliminarOpcion(int idRespuesta)
        {
            try
            {
                RespuestaDatos.Eliminar(idRespuesta);
                return "";
            }
            catch (ExcepcionDatos ex)
            {
                return ex.Message;
            }
        }
    }
}
