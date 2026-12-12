using System;

namespace ExamenUH.Entidades
{
    // Materia del examen: C#, Física o Historia.
    // CantidadPreguntas = preguntas completas que saldrían en un examen nuevo.
    public class cls_materia
    {
        public int    IdMateria { get; set; }
        public string Nombre { get; set; }
        public int    CantidadPreguntas { get; set; }
    }
}
