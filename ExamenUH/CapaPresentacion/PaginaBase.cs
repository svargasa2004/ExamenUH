using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using ExamenUH.CapaLogica;
using ExamenUH.Entidades;

namespace ExamenUH.CapaPresentacion
{
    // Todas las páginas internas heredan de esta clase en vez de System.Web.UI.Page.
    // Así la revisión de sesión y de rol está escrita una sola vez.
    public class PaginaBase : Page
    {
        public const string PaginaLogin = "~/CapaPresentacion/Login.aspx";

        // Roles que pueden abrir la página. null = cualquier usuario con sesión.
        // Cada página lo cambia si necesita algo más estricto.
        protected virtual int[] RolesPermitidos
        {
            get { return null; }
        }

        protected cls_usuario UsuarioActual
        {
            get { return Session["usuario"] as cls_usuario; }
        }

        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);
            SinCache(Response);

            if (UsuarioActual == null)
            {
                Response.Redirect(PaginaLogin);
                return;
            }

            if (RolesPermitidos != null && Array.IndexOf(RolesPermitidos, UsuarioActual.IdRol) < 0)
            {
                Response.Redirect("~/CapaPresentacion/SinAcceso.aspx");
            }
        }

        // Le pide al navegador que no guarde la página. Por eso, después de
        // cerrar sesión, el botón "Atrás" vuelve a pedirla y termina en el login.
        public static void SinCache(HttpResponse respuesta)
        {
            respuesta.Cache.SetCacheability(HttpCacheability.NoCache);
            respuesta.Cache.SetNoStore();
            respuesta.Cache.SetExpires(DateTime.UtcNow.AddMinutes(-1));
        }

        protected void MostrarMensaje(Label etiqueta, string texto, bool esError)
        {
            etiqueta.Text = Server.HtmlEncode(texto);
            etiqueta.CssClass = esError ? "aviso aviso-error" : "aviso aviso-exito";
        }

        // Color de cada materia: tema-1, tema-2 o tema-3 (definidos en Estilos.css).
        // Si se agregan más materias, los colores se repiten en ese orden.
        protected string ClaseTema(int idMateria)
        {
            return "tema-" + ((idMateria - 1) % 3 + 1);
        }

        // Texto y color de la "pastilla" con la nota de un intento (historial e inicio).
        protected string TextoNota(cls_intento intento)
        {
            if (!intento.Finalizado) return "Sin terminar";
            return intento.Nota.Value.ToString("0.##");
        }

        protected string ClaseNota(cls_intento intento)
        {
            if (!intento.Finalizado) return "chip chip-gris";
            return intento.Aprobado == true ? "chip chip-bien" : "chip chip-mal";
        }

        // Llena una lista desplegable y le agrega una primera opción vacía.
        protected void LlenarLista(DropDownList lista, object datos, string campoTexto, string campoValor, string textoInicial)
        {
            lista.DataSource = datos;
            lista.DataTextField = campoTexto;
            lista.DataValueField = campoValor;
            lista.DataBind();
            if (textoInicial != null)
            {
                lista.Items.Insert(0, new ListItem(textoInicial, "0"));
            }
        }
    }

    // Páginas que solo puede abrir el administrador (todos los CRUD).
    public class PaginaAdmin : PaginaBase
    {
        protected override int[] RolesPermitidos
        {
            get { return new int[] { RolesSistema.Administrador }; }
        }
    }
}
