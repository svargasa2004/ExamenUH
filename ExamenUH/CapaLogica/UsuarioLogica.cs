using System;
using System.Collections.Generic;
using ExamenUH.CapaDatos;
using ExamenUH.Entidades;

namespace ExamenUH.CapaLogica
{
    public static class UsuarioLogica
    {
        public const int LargoMinimoClave = 8;

        // Devuelve el usuario si el correo y la clave son correctos; si no, null.
        // A propósito no dice cuál de los dos falló.
        public static cls_usuario IniciarSesion(string correo, string clave)
        {
            if (string.IsNullOrWhiteSpace(correo) || string.IsNullOrEmpty(clave)) return null;

            cls_usuario usuario = UsuarioDatos.ObtenerPorCorreo(correo.Trim());
            if (usuario == null || !usuario.Activo) return null;

            byte[] hash = Seguridad.CalcularHash(usuario.Sal, clave);
            if (!Seguridad.HashesIguales(hash, usuario.ClaveHash)) return null;

            UsuarioDatos.RegistrarAcceso(usuario.IdUsuario);

            // El hash no tiene por qué viajar a la sesión.
            usuario.ClaveHash = null;
            usuario.Sal = null;
            return usuario;
        }

        public static List<cls_usuario> Listar()
        {
            return UsuarioDatos.Listar();
        }

        // "clave" es obligatoria al crear. Al editar, si viene vacía se deja la anterior.
        // "idUsuarioActual" es quien está usando el sistema, para que no se bloquee a sí mismo.
        public static string Guardar(cls_usuario usuario, string clave, int idUsuarioActual)
        {
            if (usuario.IdPersona == 0) return "Seleccione la persona.";
            if (usuario.IdRol == 0) return "Seleccione el rol.";

            string error = Validar.Texto(usuario.Correo, "Correo", 120);
            if (error != "") return error;
            usuario.Correo = usuario.Correo.Trim().ToLower();
            if (!Validar.Correo(usuario.Correo)) return "El correo no tiene un formato válido.";

            bool esNuevo = usuario.IdUsuario == 0;
            bool cambiaClave = !string.IsNullOrEmpty(clave);

            if (esNuevo && !cambiaClave) return "La clave es obligatoria para un usuario nuevo.";
            if (cambiaClave && clave.Length < LargoMinimoClave)
                return "La clave debe tener al menos " + LargoMinimoClave + " caracteres.";

            if (usuario.IdUsuario == idUsuarioActual)
            {
                if (!usuario.Activo) return "No puede desactivar su propio usuario.";
                if (usuario.IdRol != RolesSistema.Administrador) return "No puede quitarse el rol de administrador a sí mismo.";
            }

            try
            {
                if (esNuevo)
                {
                    usuario.Sal = Seguridad.GenerarSal();
                    usuario.ClaveHash = Seguridad.CalcularHash(usuario.Sal, clave);
                    UsuarioDatos.Insertar(usuario);
                }
                else
                {
                    UsuarioDatos.Actualizar(usuario);
                    if (cambiaClave)
                    {
                        string sal = Seguridad.GenerarSal();
                        UsuarioDatos.CambiarClave(usuario.IdUsuario, Seguridad.CalcularHash(sal, clave), sal);
                    }
                }
                return "";
            }
            catch (ExcepcionDatos ex)
            {
                return ex.Message;
            }
        }

        public static string Eliminar(int idUsuario, int idUsuarioActual)
        {
            if (idUsuario == idUsuarioActual) return "No puede eliminar su propio usuario.";
            try
            {
                UsuarioDatos.Eliminar(idUsuario);
                return "";
            }
            catch (ExcepcionDatos ex)
            {
                return ex.Message;
            }
        }
    }
}
