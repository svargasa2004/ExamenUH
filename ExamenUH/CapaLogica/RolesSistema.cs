using System;

namespace ExamenUH.CapaLogica
{
    // Ids de los tres roles que crea el script SQL. El código compara por id
    // y no por nombre, así cambiar un texto no rompe los permisos.
    public static class RolesSistema
    {
        public const int Administrador = 1;
        public const int Profesor = 2;
        public const int Alumno = 3;

        public static bool EsDelSistema(int idRol)
        {
            return idRol == Administrador || idRol == Profesor || idRol == Alumno;
        }
    }
}
