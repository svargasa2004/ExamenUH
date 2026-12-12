using System;

namespace ExamenUH.Entidades
{
    // Usuario que entra al sistema. ClaveHash y Sal solo se llenan durante
    // el login; nunca se guardan en la sesión.
    public class cls_usuario
    {
        public int       IdUsuario { get; set; }
        public int       IdPersona { get; set; }
        public string    NombreCompleto { get; set; }
        public int       IdRol { get; set; }
        public string    Rol { get; set; }
        public string    Correo { get; set; }
        public bool      Activo { get; set; }
        public DateTime? UltimoAcceso { get; set; }
        public byte[]    ClaveHash { get; set; }
        public string    Sal { get; set; }
    }
}
