using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using ExamenUH.Entidades;

namespace ExamenUH.CapaDatos
{
    public static class PersonaDatos
    {
        public static List<cls_persona> Listar()
        {
            DataTable tabla = DBconn.Consultar("sp_Persona_Listar");
            List<cls_persona> lista = new List<cls_persona>();
            foreach (DataRow fila in tabla.Rows)
            {
                cls_persona persona = new cls_persona();
                persona.IdPersona = Convert.ToInt32(fila["IdPersona"]);
                persona.IdTipo = Convert.ToInt32(fila["IdTipo"]);
                persona.Tipo = fila["Tipo"].ToString();
                persona.Identificacion = fila["Identificacion"].ToString();
                persona.Nombre = fila["Nombre"].ToString();
                persona.Apellidos = fila["Apellidos"].ToString();
                lista.Add(persona);
            }
            return lista;
        }

        public static void Insertar(cls_persona persona)
        {
            DBconn.Ejecutar("sp_Persona_Insertar",
                new SqlParameter("@IdTipo", persona.IdTipo),
                new SqlParameter("@Identificacion", persona.Identificacion),
                new SqlParameter("@Nombre", persona.Nombre),
                new SqlParameter("@Apellidos", persona.Apellidos));
        }

        public static void Actualizar(cls_persona persona)
        {
            DBconn.Ejecutar("sp_Persona_Actualizar",
                new SqlParameter("@IdPersona", persona.IdPersona),
                new SqlParameter("@IdTipo", persona.IdTipo),
                new SqlParameter("@Identificacion", persona.Identificacion),
                new SqlParameter("@Nombre", persona.Nombre),
                new SqlParameter("@Apellidos", persona.Apellidos));
        }

        public static void Eliminar(int idPersona)
        {
            DBconn.Ejecutar("sp_Persona_Eliminar",
                new SqlParameter("@IdPersona", idPersona));
        }
    }
}
