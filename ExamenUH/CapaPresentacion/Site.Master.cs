using System;
using System.IO;
using System.Web.UI.WebControls;
using ExamenUH.CapaLogica;
using ExamenUH.Entidades;

namespace ExamenUH.CapaPresentacion
{
    public partial class Site : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // La hoja de estilos se pide con la fecha en que se modificó por última vez.
            // Si el archivo cambia, la dirección cambia y el navegador descarga la versión nueva.
            string css = "~/CapaPresentacion/Estilos.css";
            long version = File.GetLastWriteTimeUtc(Server.MapPath(css)).Ticks;
            lnkEstilos.Href = ResolveUrl(css) + "?v=" + version;

            cls_usuario usuario = Session["usuario"] as cls_usuario;

            // Sin sesión (pantalla de login) no se muestra el menú.
            pnlMenu.Visible = usuario != null;
            pnlUsuario.Visible = usuario != null;
            if (usuario == null) return;

            lblIniciales.Text = Server.HtmlEncode(Iniciales(usuario.NombreCompleto));
            lblNombre.Text = Server.HtmlEncode(usuario.NombreCompleto);
            lblRol.Text = Server.HtmlEncode(usuario.Rol);

            // El menú cambia según el rol.
            if (usuario.IdRol == RolesSistema.Alumno) lnkHistorial.Text = "Mis notas";
            phAdmin.Visible = usuario.IdRol == RolesSistema.Administrador;

            MarcarPaginaActual();
        }

        // Resalta en el menú la página en la que está el usuario.
        private void MarcarPaginaActual()
        {
            string ruta = Request.AppRelativeCurrentExecutionFilePath;
            HyperLink[] enlaces = { lnkInicio, lnkHistorial, lnkPreguntas, lnkUsuarios, lnkPersonas, lnkTipos, lnkRoles };

            foreach (HyperLink enlace in enlaces)
            {
                if (string.Equals(enlace.NavigateUrl, ruta, StringComparison.OrdinalIgnoreCase))
                    enlace.CssClass = "activo";
            }

            // Editar una pregunta también cuenta como estar en "Preguntas".
            if (ruta.EndsWith("PreguntaEditar.aspx", StringComparison.OrdinalIgnoreCase))
                lnkPreguntas.CssClass = "activo";
        }

        // "Sebastian Vargas Alvarado" -> "SV"
        private string Iniciales(string nombre)
        {
            string[] partes = nombre.Split(new char[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
            string iniciales = "";
            for (int i = 0; i < partes.Length && i < 2; i++)
            {
                iniciales += char.ToUpper(partes[i][0]);
            }
            return iniciales;
        }

        protected void btnSalir_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect(PaginaBase.PaginaLogin);
        }
    }
}
