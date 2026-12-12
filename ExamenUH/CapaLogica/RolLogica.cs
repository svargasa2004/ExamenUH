using System;
using System.Collections.Generic;
using ExamenUH.CapaDatos;
using ExamenUH.Entidades;

namespace ExamenUH.CapaLogica
{
    // Los métodos que guardan o borran devuelven "" si todo salió bien,
    // o el mensaje de error que hay que mostrar.
    public static class RolLogica
    {
        public static List<cls_rol> Listar()
        {
            return RolDatos.Listar();
        }

        public static string Guardar(cls_rol rol)
        {
            string error = Validar.Texto(rol.Nombre, "Nombre", 50);
            if (error != "") return error;

            // Los permisos del sistema dependen de estos tres roles.
            if (RolesSistema.EsDelSistema(rol.IdRol))
                return "Los roles Administrador, Profesor y Alumno no se pueden modificar.";

            rol.Nombre = rol.Nombre.Trim();
            try
            {
                if (rol.IdRol == 0) RolDatos.Insertar(rol);
                else RolDatos.Actualizar(rol);
                return "";
            }
            catch (ExcepcionDatos ex)
            {
                return ex.Message;
            }
        }

        public static string Eliminar(int idRol)
        {
            if (RolesSistema.EsDelSistema(idRol))
                return "Los roles Administrador, Profesor y Alumno no se pueden eliminar.";
            try
            {
                RolDatos.Eliminar(idRol);
                return "";
            }
            catch (ExcepcionDatos ex)
            {
                return ex.Message;
            }
        }
    }
}
