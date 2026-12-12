using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using ExamenUH.Entidades;

namespace ExamenUH.CapaDatos
{
    public static class TipoDatos
    {
        public static List<cls_tipo> Listar()
        {
            DataTable tabla = DBconn.Consultar("sp_Tipo_Listar");
            List<cls_tipo> lista = new List<cls_tipo>();
            foreach (DataRow fila in tabla.Rows)
            {
                cls_tipo tipo = new cls_tipo();
                tipo.IdTipo = Convert.ToInt32(fila["IdTipo"]);
                tipo.Descripcion = fila["Descripcion"].ToString();
                lista.Add(tipo);
            }
            return lista;
        }

        public static void Insertar(cls_tipo tipo)
        {
            DBconn.Ejecutar("sp_Tipo_Insertar",
                new SqlParameter("@Descripcion", tipo.Descripcion));
        }

        public static void Actualizar(cls_tipo tipo)
        {
            DBconn.Ejecutar("sp_Tipo_Actualizar",
                new SqlParameter("@IdTipo", tipo.IdTipo),
                new SqlParameter("@Descripcion", tipo.Descripcion));
        }

        public static void Eliminar(int idTipo)
        {
            DBconn.Ejecutar("sp_Tipo_Eliminar",
                new SqlParameter("@IdTipo", idTipo));
        }
    }
}
