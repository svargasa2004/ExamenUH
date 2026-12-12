using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using ExamenUH.Entidades;

namespace ExamenUH.CapaDatos
{
    public static class IntentoDatos
    {
        private static cls_intento Convertir(DataRow fila)
        {
            cls_intento intento = new cls_intento();
            intento.IdIntento = Convert.ToInt32(fila["IdIntento"]);
            intento.IdUsuario = Convert.ToInt32(fila["IdUsuario"]);
            intento.Estudiante = fila["Estudiante"].ToString();
            intento.IdMateria = Convert.ToInt32(fila["IdMateria"]);
            intento.Materia = fila["Materia"].ToString();
            intento.FechaInicio = Convert.ToDateTime(fila["FechaInicio"]);
            intento.FechaFin = Leer.FechaNula(fila, "FechaFin");
            intento.TotalPreguntas = Convert.ToInt32(fila["TotalPreguntas"]);
            intento.Aciertos = Leer.EnteroNulo(fila, "Aciertos");
            intento.Nota = Leer.DecimalNulo(fila, "Nota");
            intento.Aprobado = Leer.BoolNulo(fila, "Aprobado");
            intento.Finalizado = Convert.ToBoolean(fila["Finalizado"]);
            return intento;
        }

        // Crea el intento con sus preguntas y devuelve el id.
        public static int Iniciar(int idUsuario, int idMateria)
        {
            return DBconn.EjecutarEscalar("sp_Intento_Iniciar",
                new SqlParameter("@IdUsuario", idUsuario),
                new SqlParameter("@IdMateria", idMateria));
        }

        public static cls_intento Obtener(int idIntento)
        {
            DataTable tabla = DBconn.Consultar("sp_Intento_Obtener",
                new SqlParameter("@IdIntento", idIntento));
            if (tabla.Rows.Count == 0) return null;
            return Convertir(tabla.Rows[0]);
        }

        // idUsuario = 0 trae los intentos de todos.
        public static List<cls_intento> Listar(int idUsuario)
        {
            DataTable tabla = DBconn.Consultar("sp_Intento_Listar",
                new SqlParameter("@IdUsuario", idUsuario));
            List<cls_intento> lista = new List<cls_intento>();
            foreach (DataRow fila in tabla.Rows)
            {
                lista.Add(Convertir(fila));
            }
            return lista;
        }

        public static List<cls_intento_pregunta> Preguntas(int idIntento, int idUsuario)
        {
            DataTable tabla = DBconn.Consultar("sp_Intento_Preguntas",
                new SqlParameter("@IdIntento", idIntento),
                new SqlParameter("@IdUsuario", idUsuario));
            List<cls_intento_pregunta> lista = new List<cls_intento_pregunta>();
            foreach (DataRow fila in tabla.Rows)
            {
                cls_intento_pregunta pregunta = new cls_intento_pregunta();
                pregunta.Orden = Convert.ToInt32(fila["Orden"]);
                pregunta.IdPregunta = Convert.ToInt32(fila["IdPregunta"]);
                pregunta.Descripcion = fila["Descripcion"].ToString();
                int? elegida = Leer.EnteroNulo(fila, "IdRespuesta");
                pregunta.IdRespuestaElegida = elegida ?? 0;     // 0 = todavía sin responder
                lista.Add(pregunta);
            }
            return lista;
        }

        public static void GuardarRespuesta(int idIntento, int idUsuario, int idPregunta, int idRespuesta)
        {
            DBconn.Ejecutar("sp_Intento_GuardarRespuesta",
                new SqlParameter("@IdIntento", idIntento),
                new SqlParameter("@IdUsuario", idUsuario),
                new SqlParameter("@IdPregunta", idPregunta),
                new SqlParameter("@IdRespuesta", idRespuesta));
        }

        public static List<cls_detalle_resultado> Detalle(int idIntento)
        {
            DataTable tabla = DBconn.Consultar("sp_Intento_Detalle",
                new SqlParameter("@IdIntento", idIntento));
            List<cls_detalle_resultado> lista = new List<cls_detalle_resultado>();
            foreach (DataRow fila in tabla.Rows)
            {
                cls_detalle_resultado detalle = new cls_detalle_resultado();
                detalle.Orden = Convert.ToInt32(fila["Orden"]);
                detalle.Pregunta = fila["Pregunta"].ToString();
                detalle.RespuestaElegida = fila["RespuestaElegida"].ToString();
                detalle.EsCorrecta = Convert.ToBoolean(fila["EsCorrecta"]);
                detalle.RespuestaCorrecta = fila["RespuestaCorrecta"].ToString();
                lista.Add(detalle);
            }
            return lista;
        }

        public static void Finalizar(int idIntento, int idUsuario, int aciertos, decimal nota, bool aprobado)
        {
            DBconn.Ejecutar("sp_Intento_Finalizar",
                new SqlParameter("@IdIntento", idIntento),
                new SqlParameter("@IdUsuario", idUsuario),
                new SqlParameter("@Aciertos", aciertos),
                new SqlParameter("@Nota", nota),
                new SqlParameter("@Aprobado", aprobado));
        }
    }
}
