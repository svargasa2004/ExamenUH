using System;

namespace ExamenUH.Entidades
{
    // Una opción de respuesta de una pregunta.
    public class cls_respuesta
    {
        public int    IdRespuesta { get; set; }
        public int    IdPregunta { get; set; }
        public string Descripcion { get; set; }
        public bool   Correcta { get; set; }
    }
}
