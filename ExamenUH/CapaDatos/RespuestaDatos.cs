using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using ExamenUH.Entidades;

namespace ExamenUH.CapaDatos
{
    public static class RespuestaDatos
    {
        public static List<cls_respuesta> ListarPorPregunta(int idPregunta)
        {
            DataTable tabla = DBconn.Consultar("sp_Respuesta_ListarPorPregunta",
                new SqlParameter("@IdPregunta", idPregunta));
            List<cls_respuesta> lista = new List<cls_respuesta>();
            foreach (DataRow fila in tabla.Rows)
            {
                cls_respuesta respuesta = new cls_respuesta();
                respuesta.IdRespuesta = Convert.ToInt32(fila["IdRespuesta"]);
                respuesta.IdPregunta = Convert.ToInt32(fila["IdPregunta"]);
                respuesta.Descripcion = fila["Descripcion"].ToString();
                respuesta.Correcta = Convert.ToBoolean(fila["Correcta"]);
                lista.Add(respuesta);
            }
            return lista;
        }

        public static void Insertar(cls_respuesta respuesta)
        {
            DBconn.Ejecutar("sp_Respuesta_Insertar",
                new SqlParameter("@IdPregunta", respuesta.IdPregunta),
                new SqlParameter("@Descripcion", respuesta.Descripcion),
                new SqlParameter("@Correcta", respuesta.Correcta));
        }

        public static void Actualizar(cls_respuesta respuesta)
        {
            DBconn.Ejecutar("sp_Respuesta_Actualizar",
                new SqlParameter("@IdRespuesta", respuesta.IdRespuesta),
                new SqlParameter("@Descripcion", respuesta.Descripcion),
                new SqlParameter("@Correcta", respuesta.Correcta));
        }

        public static void Eliminar(int idRespuesta)
        {
            DBconn.Ejecutar("sp_Respuesta_Eliminar",
                new SqlParameter("@IdRespuesta", idRespuesta));
        }
    }
}
