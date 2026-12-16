using System;
using System.Globalization;
using ExamenUH.CapaLogica;
using ExamenUH.Entidades;

namespace ExamenUH.CapaPresentacion
{
    // Muestra el resultado de un intento: Notafinal.aspx?id=5
    // La nota ya viene calculada y guardada por la capa lógica; aquí solo se muestra.
    public partial class Notafinal : PaginaBase
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            lnkOtro.Visible = UsuarioActual.IdRol == RolesSistema.Alumno;
            if (IsPostBack) return;

            int idIntento;
            int.TryParse(Request.QueryString["id"], out idIntento);

            // ObtenerIntento devuelve null si no existe o si es de otro alumno.
            cls_intento intento = ExamenLogica.ObtenerIntento(idIntento, UsuarioActual);
            if (intento == null)
            {
                pnlResultado.Visible = false;
                MostrarMensaje(lblMensaje, "No se encontró el examen.", true);
                return;
            }

            pnlPagina.CssClass = "examen " + ClaseTema(intento.IdMateria);

            if (!intento.Finalizado)
            {
                pnlResultado.Visible = false;
                MostrarMensaje(lblMensaje, "Este examen no se terminó, así que no tiene nota.", true);
                return;
            }

            decimal nota = intento.Nota.Value;
            litNota.Text = nota.ToString("0.##");
            // El anillo usa la nota para saber cuánto llenarse (con punto decimal, como pide CSS).
            anillo.Attributes["style"] = "--nota:" + nota.ToString(CultureInfo.InvariantCulture);

            litMateria.Text = Server.HtmlEncode("Examen de " + intento.Materia);
            lblEstudiante.Text = Server.HtmlEncode(intento.Estudiante + ", " + intento.FechaInicio.ToString("dd/MM/yyyy HH:mm"));
            litCorrectas.Text = intento.Aciertos.ToString();
            litIncorrectas.Text = (intento.TotalPreguntas - intento.Aciertos.Value).ToString();
            litTotal.Text = intento.TotalPreguntas.ToString();

            lblEstado.Text = intento.Estado;
            lblEstado.CssClass = intento.Aprobado == true ? "resultado aprobado" : "resultado reprobado";

            rptDetalle.DataSource = ExamenLogica.ObtenerDetalle(intento.IdIntento);
            rptDetalle.DataBind();
        }
    }
}
