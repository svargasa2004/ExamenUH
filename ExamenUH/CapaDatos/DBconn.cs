using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace ExamenUH.CapaDatos
{
    // Único lugar del proyecto que abre conexiones. Todas las consultas pasan
    // por aquí y siempre son procedimientos almacenados con parámetros.
    public static class DBconn
    {
        private static SqlConnection ObtenerConexion()
        {
            string cadena = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            SqlConnection conexion = new SqlConnection(cadena);
            conexion.Open();
            return conexion;
        }

        private static SqlCommand CrearComando(string procedimiento, SqlConnection conexion, SqlParameter[] parametros)
        {
            SqlCommand cmd = new SqlCommand(procedimiento, conexion);
            cmd.CommandType = CommandType.StoredProcedure;
            if (parametros != null)
            {
                cmd.Parameters.AddRange(parametros);
            }
            return cmd;
        }

        // Para insertar, actualizar o eliminar (no devuelve filas).
        // "params" permite pasar cero, uno o varios parámetros separados por coma.
        public static void Ejecutar(string procedimiento, params SqlParameter[] parametros)
        {
            try
            {
                using (SqlConnection conexion = ObtenerConexion())
                {
                    SqlCommand cmd = CrearComando(procedimiento, conexion, parametros);
                    cmd.ExecuteNonQuery();
                }
            }
            catch (SqlException ex)
            {
                throw Traducir(ex);
            }
        }

        // Para consultas: devuelve las filas en una tabla en memoria.
        public static DataTable Consultar(string procedimiento, params SqlParameter[] parametros)
        {
            try
            {
                using (SqlConnection conexion = ObtenerConexion())
                {
                    SqlCommand cmd = CrearComando(procedimiento, conexion, parametros);
                    DataTable tabla = new DataTable();
                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        tabla.Load(reader);
                    }
                    return tabla;
                }
            }
            catch (SqlException ex)
            {
                throw Traducir(ex);
            }
        }

        // Para procedimientos que devuelven un solo valor (por ejemplo, un id nuevo).
        public static int EjecutarEscalar(string procedimiento, params SqlParameter[] parametros)
        {
            try
            {
                using (SqlConnection conexion = ObtenerConexion())
                {
                    SqlCommand cmd = CrearComando(procedimiento, conexion, parametros);
                    return Convert.ToInt32(cmd.ExecuteScalar());
                }
            }
            catch (SqlException ex)
            {
                throw Traducir(ex);
            }
        }

        // Convierte los errores conocidos de SQL Server en mensajes entendibles.
        // Los demás se dejan pasar tal cual para poder ver el error real.
        private static Exception Traducir(SqlException ex)
        {
            if (ex.Number == 50001)                       // THROW de nuestros procedimientos
                return new ExcepcionDatos(ex.Message);
            if (ex.Number == 547)                         // llave foránea
                return new ExcepcionDatos("No se puede completar: el registro está siendo usado en otra parte.");
            if (ex.Number == 2627 || ex.Number == 2601)   // valor repetido en un campo único
                return new ExcepcionDatos("Ya existe un registro con esos datos.");
            return ex;
        }
    }
}
