using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using ExamenUH.Entidades;

namespace ExamenUH.CapaDatos
{
    public static class RolDatos
    {
        public static List<cls_rol> Listar()
        {
            DataTable tabla = DBconn.Consultar("sp_Rol_Listar");
            List<cls_rol> lista = new List<cls_rol>();
            foreach (DataRow fila in tabla.Rows)
            {
                cls_rol rol = new cls_rol();
                rol.IdRol = Convert.ToInt32(fila["IdRol"]);
                rol.Nombre = fila["Nombre"].ToString();
                lista.Add(rol);
            }
            return lista;
        }

        public static void Insertar(cls_rol rol)
        {
            DBconn.Ejecutar("sp_Rol_Insertar",
                new SqlParameter("@Nombre", rol.Nombre));
        }

        public static void Actualizar(cls_rol rol)
        {
            DBconn.Ejecutar("sp_Rol_Actualizar",
                new SqlParameter("@IdRol", rol.IdRol),
                new SqlParameter("@Nombre", rol.Nombre));
        }

        public static void Eliminar(int idRol)
        {
            DBconn.Ejecutar("sp_Rol_Eliminar",
                new SqlParameter("@IdRol", idRol));
        }
    }
}
