using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using ExamenUH.CapaLogica;
using ExamenUH.Entidades;

namespace ExamenUH.CapaPresentacion
{
    // Esta página solo muestra y recoge datos. Guardar, validar y calificar
    // lo hace ExamenLogica, y las respuestas quedan en la base de datos.
    public partial class Examen : PaginaBase
    {
        protected override int[] RolesPermitidos
        {
            get { return new int[] { RolesSistema.Alumno }; }
        }

        // El intento que está haciendo este usuario (lo crea Inicio.aspx).
        private int IdIntento
        {
            get { return Session["idIntento"] == null ? 0 : (int)Session["idIntento"]; }
        }

        // La pregunta que se ve en pantalla. Se guarda en el ViewState de la página
        // (y no en Session) para que siempre coincida con lo que el usuario está viendo.
        private int Indice
        {
            get { return ViewState["indice"] == null ? 0 : (int)ViewState["indice"]; }
            set { ViewState["indice"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IdIntento == 0)
            {
                Response.Redirect("~/CapaPresentacion/Inicio.aspx");
                return;
            }

            if (!IsPostBack)
            {
                cls_intento intento = ExamenLogica.ObtenerIntento(IdIntento, UsuarioActual);
                if (intento == null || intento.Finalizado)
                {
                    // Ya se calificó (por ejemplo, desde otra pestaña): se muestra el resultado.
                    Session.Remove("idIntento");
                    Response.Redirect("~/CapaPresentacion/Notafinal.aspx?id=" + (intento == null ? 0 : intento.IdIntento));
                    return;
                }
                litMateria.Text = Server.HtmlEncode(intento.Materia);
                ViewState["tema"] = ClaseTema(intento.IdMateria);

                // Si vuelve a un examen a medias, sigue en la primera pregunta sin responder.
                List<cls_intento_pregunta> preguntas = ObtenerPreguntas();
                Indice = 0;
                for (int i = preguntas.Count - 1; i >= 0; i--)
                {
                    if (preguntas[i].IdRespuestaElegida == 0) Indice = i;
                }
                MostrarPregunta(preguntas);
            }

            // El color de la materia se vuelve a poner en cada carga.
            pnlExamen.CssClass = "examen " + ViewState["tema"];
        }

        private List<cls_intento_pregunta> ObtenerPreguntas()
        {
            return ExamenLogica.ObtenerPreguntas(IdIntento, UsuarioActual.IdUsuario);
        }

        private void MostrarPregunta(List<cls_intento_pregunta> preguntas)
        {
            if (preguntas.Count == 0)
            {
                Session.Remove("idIntento");
                Response.Redirect("~/CapaPresentacion/Inicio.aspx");
                return;
            }

            cls_intento_pregunta actual = preguntas[Indice];
            bool esUltima = Indice == preguntas.Count - 1;

            lblProgreso.Text = "Pregunta " + (Indice + 1) + " de " + preguntas.Count;
            relleno.Style["width"] = ((Indice + 1) * 100 / preguntas.Count) + "%";
            lblNumero.Text = (Indice + 1).ToString();
            lblPregunta.Text = Server.HtmlEncode(actual.Descripcion);

            // Se recorren las opciones que existan: no se asume cuántas son.
            rblOpciones.Items.Clear();
            foreach (cls_respuesta opcion in ExamenLogica.ObtenerOpciones(actual.IdPregunta))
            {
                ListItem item = new ListItem(Server.HtmlEncode(opcion.Descripcion), opcion.IdRespuesta.ToString());
                item.Selected = opcion.IdRespuesta == actual.IdRespuestaElegida;   // vuelve a marcar lo que eligió
                rblOpciones.Items.Add(item);
            }

            btnAnterior.Enabled = Indice > 0;
            btnSiguiente.Text = esUltima ? "Terminar examen" : "Siguiente";
            btnSiguiente.OnClientClick = esUltima
                ? "return confirm('¿Terminar el examen? Después ya no podrá cambiar sus respuestas.');"
                : "";

            // Mapa de preguntas y cuántas lleva respondidas.
            int respondidas = 0;
            foreach (cls_intento_pregunta p in preguntas)
            {
                if (p.IdRespuestaElegida != 0) respondidas++;
            }
            lblRespondidas.Text = respondidas + " de " + preguntas.Count + " respondidas";
            rptMapa.DataSource = preguntas;
            rptMapa.DataBind();
        }

        // Clase de cada círculo del mapa: la pregunta actual resalta, las respondidas se rellenan.
        protected string ClasePunto(int idRespuestaElegida, int indice)
        {
            if (indice == Indice) return "punto actual";
            if (idRespuestaElegida != 0) return "punto respondida";
            return "punto";
        }

        // Guarda la opción marcada en la pregunta actual. Devuelve "" si todo bien.
        private string GuardarActual(List<cls_intento_pregunta> preguntas, bool esObligatoria)
        {
            if (rblOpciones.SelectedValue == "")
            {
                return esObligatoria ? "Seleccione una respuesta antes de continuar." : "";
            }

            int idRespuesta = int.Parse(rblOpciones.SelectedValue);
            int idPregunta = preguntas[Indice].IdPregunta;
            return ExamenLogica.GuardarRespuesta(IdIntento, UsuarioActual.IdUsuario, idPregunta, idRespuesta);
        }

        protected void btnSiguiente_Click(object sender, EventArgs e)
        {
            List<cls_intento_pregunta> preguntas = ObtenerPreguntas();

            string error = GuardarActual(preguntas, true);
            if (error != "")
            {
                MostrarMensaje(lblMensaje, error, true);
                return;
            }

            if (Indice == preguntas.Count - 1)
            {
                int idIntento = IdIntento;
                error = ExamenLogica.Finalizar(idIntento, UsuarioActual.IdUsuario);
                if (error != "")
                {
                    MostrarMensaje(lblMensaje, error, true);
                    return;
                }

                // El examen terminó: se olvida de la sesión para que no se pueda seguir respondiendo.
                Session.Remove("idIntento");
                Response.Redirect("~/CapaPresentacion/Notafinal.aspx?id=" + idIntento);
                return;
            }

            Indice = Indice + 1;
            MostrarPregunta(ObtenerPreguntas());
        }

        protected void btnAnterior_Click(object sender, EventArgs e)
        {
            // Al volver atrás no es obligatorio responder, pero si marcó algo se guarda.
            if (!GuardarYMostrarError()) return;
            if (Indice > 0) Indice = Indice - 1;
            MostrarPregunta(ObtenerPreguntas());
        }

        // Clic en un círculo del mapa: guarda lo marcado y salta a esa pregunta.
        protected void rptMapa_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName != "Ir") return;
            if (!GuardarYMostrarError()) return;
            Indice = int.Parse(e.CommandArgument.ToString());
            MostrarPregunta(ObtenerPreguntas());
        }

        private bool GuardarYMostrarError()
        {
            string error = GuardarActual(ObtenerPreguntas(), false);
            if (error != "")
            {
                MostrarMensaje(lblMensaje, error, true);
                return false;
            }
            return true;
        }
    }
}
