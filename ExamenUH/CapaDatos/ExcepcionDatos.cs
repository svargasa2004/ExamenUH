using System;

namespace ExamenUH.CapaDatos
{
    // Error "esperado" de la base de datos (por ejemplo, correo repetido).
    // Su mensaje se le puede mostrar al usuario sin problema.
    public class ExcepcionDatos : Exception
    {
        public ExcepcionDatos(string mensaje) : base(mensaje)
        {
        }
    }
}
