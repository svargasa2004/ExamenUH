using System;
using ExamenUH.CapaLogica;
using ExamenUH.Entidades;

namespace ExamenUH.CapaPresentacion
{
    // El login no hereda de PaginaBase porque se tiene que poder abrir sin sesión.
    public partial class Login : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            PaginaBase.SinCache(Response);

            // Si ya inició sesión, no tiene sentido mostrarle el login otra vez.
            if (Session["usuario"] != null)
            {
                Response.Redirect("~/CapaPresentacion/Inicio.aspx");
            }
        }

        protected void btnEntrar_Click(object sender, EventArgs e)
        {
            cls_usuario usuario;
            try
            {
                usuario = UsuarioLogica.IniciarSesion(txtCorreo.Text, txtClave.Text);
            }
            catch (Exception)
            {
                Mostrar("No se pudo conectar con la base de datos. Intente más tarde.");
                return;
            }

            // Mismo mensaje si falla el correo o la clave: así no se revela
            // qué correos existen en el sistema.
            if (usuario == null)
            {
                Mostrar("Correo o clave incorrectos.");
                return;
            }

            Session["usuario"] = usuario;
            Response.Redirect("~/CapaPresentacion/Inicio.aspx");
        }

        private void Mostrar(string texto)
        {
            lblMensaje.Text = Server.HtmlEncode(texto);
            lblMensaje.CssClass = "aviso aviso-error";
        }
    }
}
