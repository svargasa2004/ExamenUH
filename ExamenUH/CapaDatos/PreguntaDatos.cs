using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using ExamenUH.Entidades;

namespace ExamenUH.CapaDatos
{
    public static class PreguntaDatos
    {
        private static cls_pregunta Convertir(DataRow fila)
        {
            cls_pregunta pregunta = new cls_pregunta();
            pregunta.IdPregunta = Convert.ToInt32(fila["IdPregunta"]);
            pregunta.IdMateria = Convert.ToInt32(fila["IdMateria"]);
            pregunta.Materia = fila["Materia"].ToString();
            pregunta.Descripcion = fila["Descripcion"].ToString();
            pregunta.CantidadOpciones = Convert.ToInt32(fila["CantidadOpciones"]);
            pregunta.CantidadCorrectas = Convert.ToInt32(fila["CantidadCorrectas"]);
            return pregunta;
        }

        // idMateria = 0 trae las preguntas de todas las materias.
        public static List<cls_pregunta> Listar(int idMateria)
        {
            DataTable tabla = DBconn.Consultar("sp_Pregunta_Listar",
                new SqlParameter("@IdMateria", idMateria));
            List<cls_pregunta> lista = new List<cls_pregunta>();
            foreach (DataRow fila in tabla.Rows)
            {
                lista.Add(Convertir(fila));
            }
            return lista;
        }

        public static cls_pregunta Obtener(int idPregunta)
        {
            DataTable tabla = DBconn.Consultar("sp_Pregunta_Obtener",
                new SqlParameter("@IdPregunta", idPregunta));
            if (tabla.Rows.Count == 0) return null;
            return Convertir(tabla.Rows[0]);
        }

        // Devuelve el id de la pregunta nueva.
        public static int Insertar(cls_pregunta pregunta)
        {
            return DBconn.EjecutarEscalar("sp_Pregunta_Insertar",
                new SqlParameter("@IdMateria", pregunta.IdMateria),
                new SqlParameter("@Descripcion", pregunta.Descripcion));
        }

        public static void Actualizar(cls_pregunta pregunta)
        {
            DBconn.Ejecutar("sp_Pregunta_Actualizar",
                new SqlParameter("@IdPregunta", pregunta.IdPregunta),
                new SqlParameter("@IdMateria", pregunta.IdMateria),
                new SqlParameter("@Descripcion", pregunta.Descripcion));
        }

        public static void Eliminar(int idPregunta)
        {
            DBconn.Ejecutar("sp_Pregunta_Eliminar",
                new SqlParameter("@IdPregunta", idPregunta));
        }
    }
}
