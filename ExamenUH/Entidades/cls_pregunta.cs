using System;

namespace ExamenUH.Entidades
{
    // Una pregunta del banco. Las cantidades vienen calculadas desde la base
    // para saber si la pregunta ya se puede usar en un examen.
    public class cls_pregunta
    {
        public int    IdPregunta { get; set; }
        public int    IdMateria { get; set; }
        public string Materia { get; set; }
        public string Descripcion { get; set; }
        public int    CantidadOpciones { get; set; }
        public int    CantidadCorrectas { get; set; }

        // Lista para examen = al menos 2 opciones y exactamente 1 correcta.
        public bool EstaCompleta
        {
            get { return CantidadOpciones >= 2 && CantidadCorrectas == 1; }
        }

        public string Estado
        {
            get
            {
                if (EstaCompleta) return "Lista";
                if (CantidadOpciones < 2) return "Faltan opciones";
                return "Falta marcar la correcta";
            }
        }
    }
}
