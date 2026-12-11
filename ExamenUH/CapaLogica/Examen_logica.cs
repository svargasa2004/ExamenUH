using ExamenUH.CapaDatos;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using ExamenUH.CapaLogica;
using System.EnterpriseServices.Internal;
using System.Diagnostics.Contracts;

namespace ExamenUH.CapaLogica
{
    public class Examen_logica
    {

       public static List<cls_pregunta>  Listapreguntas = new List<cls_pregunta>();
        
        public static List<cls_pregunta> ObtenerPreguntas()
        {
          int retorno = 0;
            SqlConnection Conn = new SqlConnection();

            try
            {

                using (Conn = CapaLogica.DBconn.obtenerConexion())
                {
                    SqlCommand cmd = new SqlCommand("sp_consultapreguntas ", Conn)
                    {
                        CommandType = CommandType.StoredProcedure
                    };
                    
                    retorno = cmd.ExecuteNonQuery();
                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            cls_pregunta pregunta = new cls_pregunta();
                            pregunta.id = reader.GetInt32(0);
                            pregunta.descripcion = reader.GetString(1);

                            Listapreguntas.Add(pregunta);
                        }

                    }
                }
            }
            catch (System.Data.SqlClient.SqlException ex)
            {
                return Listapreguntas;
            }
            finally
            {
                Conn.Close();
                Conn.Dispose();
            }

            return Listapreguntas;
        }

   
        public static List<cls_respuesta> ObtenerRespuestas(int codigopregunta)
        {

            List<cls_respuesta> Listarespuesta = new List<cls_respuesta>();
            int retorno = 0;
            SqlConnection Conn = new SqlConnection();

            try
            {

                using (Conn = CapaLogica.DBconn.obtenerConexion())
                {
                    SqlCommand cmd = new SqlCommand("sp_pregunta ", Conn)
                    {
                        CommandType = CommandType.StoredProcedure
                    };

                    cmd.Parameters.AddWithValue("@codigopregunta", codigopregunta);
                    retorno = cmd.ExecuteNonQuery();
                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            cls_respuesta respuesta = new cls_respuesta();
                            respuesta.id = reader.GetInt32(0);
                            respuesta.descripcion = reader.GetString(4);
                            respuesta.corecta = reader.GetBoolean(5);
                            respuesta.idpregunta = reader.GetInt32(2);

                            Listarespuesta.Add(respuesta);
                        }

                    }
                }
            }
            catch (System.Data.SqlClient.SqlException ex)
            {
                return Listarespuesta;
            }
            finally
            {
                Conn.Close();
                Conn.Dispose();
            }

            return Listarespuesta;
        }

    }
}