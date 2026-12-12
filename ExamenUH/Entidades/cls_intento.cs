using System;

namespace ExamenUH.Entidades
{
    // Una vez que un usuario hizo (o empezó) el examen de una materia.
    // Los campos con "?" quedan vacíos hasta que el examen se termina.
    public class cls_intento
    {
        public int       IdIntento { get; set; }
        public int       IdUsuario { get; set; }
        public string    Estudiante { get; set; }
        public int       IdMateria { get; set; }
        public string    Materia { get; set; }
        public DateTime  FechaInicio { get; set; }
        public DateTime? FechaFin { get; set; }
        public int       TotalPreguntas { get; set; }
        public int?      Aciertos { get; set; }
        public decimal?  Nota { get; set; }
        public bool?     Aprobado { get; set; }
        public bool      Finalizado { get; set; }

        // Texto listo para mostrar en el historial.
        public string Estado
        {
            get
            {
                if (!Finalizado) return "Sin terminar";
                if (Aprobado == true) return "Aprobado";
                return "Reprobado";
            }
        }
    }
}
