using System;

namespace ExamenUH.Entidades
{
    // Una fila del resultado: qué respondió el usuario y cuál era la correcta.
    public class cls_detalle_resultado
    {
        public int    Orden { get; set; }
        public string Pregunta { get; set; }
        public string RespuestaElegida { get; set; }
        public bool   EsCorrecta { get; set; }
        public string RespuestaCorrecta { get; set; }
    }
}
