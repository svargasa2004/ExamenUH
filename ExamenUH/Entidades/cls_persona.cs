using System;

namespace ExamenUH.Entidades
{
    // Datos personales. "Tipo" trae el nombre del tipo para mostrarlo en las tablas.
    public class cls_persona
    {
        public int    IdPersona { get; set; }
        public int    IdTipo { get; set; }
        public string Tipo { get; set; }
        public string Identificacion { get; set; }
        public string Nombre { get; set; }
        public string Apellidos { get; set; }
    }
}
