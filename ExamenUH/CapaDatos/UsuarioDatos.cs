using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using ExamenUH.Entidades;

namespace ExamenUH.CapaDatos
{
    public static class UsuarioDatos
    {
        private static cls_usuario Convertir(DataRow fila)
        {
            cls_usuario usuario = new cls_usuario();
            usuario.IdUsuario = Convert.ToInt32(fila["IdUsuario"]);
            usuario.IdPersona = Convert.ToInt32(fila["IdPersona"]);
            usuario.NombreCompleto = fila["NombreCompleto"].ToString();
            usuario.IdRol = Convert.ToInt32(fila["IdRol"]);
            usuario.Rol = fila["Rol"].ToString();
            usuario.Correo = fila["Correo"].ToString();
            usuario.Activo = Convert.ToBoolean(fila["Activo"]);
            usuario.UltimoAcceso = Leer.FechaNula(fila, "UltimoAcceso");
            return usuario;
        }

        public static List<cls_usuario> Listar()
        {
            DataTable tabla = DBconn.Consultar("sp_Usuario_Listar");
            List<cls_usuario> lista = new List<cls_usuario>();
            foreach (DataRow fila in tabla.Rows)
            {
                lista.Add(Convertir(fila));
            }
            return lista;
        }

        // Devuelve null si el correo no existe. Es el único método que trae el hash.
        public static cls_usuario ObtenerPorCorreo(string correo)
        {
            DataTable tabla = DBconn.Consultar("sp_Usuario_ObtenerPorCorreo",
                new SqlParameter("@Correo", correo));

            if (tabla.Rows.Count == 0) return null;

            DataRow fila = tabla.Rows[0];
            cls_usuario usuario = Convertir(fila);
            usuario.ClaveHash = (byte[])fila["ClaveHash"];
            usuario.Sal = fila["Sal"].ToString();
            return usuario;
        }

        public static void RegistrarAcceso(int idUsuario)
        {
            DBconn.Ejecutar("sp_Usuario_RegistrarAcceso",
                new SqlParameter("@IdUsuario", idUsuario));
        }

        public static void Insertar(cls_usuario usuario)
        {
            DBconn.Ejecutar("sp_Usuario_Insertar",
                new SqlParameter("@IdPersona", usuario.IdPersona),
                new SqlParameter("@IdRol", usuario.IdRol),
                new SqlParameter("@Correo", usuario.Correo),
                new SqlParameter("@ClaveHash", usuario.ClaveHash),
                new SqlParameter("@Sal", usuario.Sal),
                new SqlParameter("@Activo", usuario.Activo));
        }

        public static void Actualizar(cls_usuario usuario)
        {
            DBconn.Ejecutar("sp_Usuario_Actualizar",
                new SqlParameter("@IdUsuario", usuario.IdUsuario),
                new SqlParameter("@IdPersona", usuario.IdPersona),
                new SqlParameter("@IdRol", usuario.IdRol),
                new SqlParameter("@Correo", usuario.Correo),
                new SqlParameter("@Activo", usuario.Activo));
        }

        public static void CambiarClave(int idUsuario, byte[] claveHash, string sal)
        {
            DBconn.Ejecutar("sp_Usuario_CambiarClave",
                new SqlParameter("@IdUsuario", idUsuario),
                new SqlParameter("@ClaveHash", claveHash),
                new SqlParameter("@Sal", sal));
        }

        public static void Eliminar(int idUsuario)
        {
            DBconn.Ejecutar("sp_Usuario_Eliminar",
                new SqlParameter("@IdUsuario", idUsuario));
        }
    }
}
