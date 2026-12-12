using System;

namespace ExamenUH.Entidades
{
    // Una pregunta dentro de un intento, con la opción que el usuario eligió (0 si todavía no responde).
    public class cls_intento_pregunta
    {
        public int    Orden { get; set; }
        public int    IdPregunta { get; set; }
        public string Descripcion { get; set; }
        public int    IdRespuestaElegida { get; set; }
    }
}
