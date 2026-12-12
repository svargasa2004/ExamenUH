using System;
using System.Collections.Generic;
using ExamenUH.CapaDatos;
using ExamenUH.Entidades;

namespace ExamenUH.CapaLogica
{
    public static class PersonaLogica
    {
        public static List<cls_persona> Listar()
        {
            return PersonaDatos.Listar();
        }

        public static string Guardar(cls_persona persona)
        {
            if (persona.IdTipo == 0) return "Seleccione el tipo de identificación.";

            string error = Validar.Texto(persona.Identificacion, "Identificación", 30);
            if (error == "") error = Validar.Texto(persona.Nombre, "Nombre", 60);
            if (error == "") error = Validar.Texto(persona.Apellidos, "Apellidos", 80);
            if (error != "") return error;

            persona.Identificacion = persona.Identificacion.Trim();
            persona.Nombre = persona.Nombre.Trim();
            persona.Apellidos = persona.Apellidos.Trim();
            try
            {
                if (persona.IdPersona == 0) PersonaDatos.Insertar(persona);
                else PersonaDatos.Actualizar(persona);
                return "";
            }
            catch (ExcepcionDatos ex)
            {
                return ex.Message;
            }
        }

        public static string Eliminar(int idPersona)
        {
            try
            {
                PersonaDatos.Eliminar(idPersona);
                return "";
            }
            catch (ExcepcionDatos ex)
            {
                return ex.Message;
            }
        }
    }
}
