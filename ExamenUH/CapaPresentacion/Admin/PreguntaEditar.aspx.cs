using System;
using System.Web.UI.WebControls;
using ExamenUH.CapaLogica;
using ExamenUH.Entidades;

namespace ExamenUH.CapaPresentacion.Admin
{
    // Maestro-detalle: PreguntaEditar.aspx (nueva) o PreguntaEditar.aspx?id=5 (editar).
    public partial class PreguntaEditar : PaginaAdmin
    {
        private int IdPregunta
        {
            get
            {
                int id;
                int.TryParse(Request.QueryString["id"], out id);
                return id;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            LlenarLista(ddlMateria, MateriaLogica.Listar(), "Nombre", "IdMateria", "Seleccione...");

            if (IdPregunta == 0)
            {
                litTitulo.Text = "Nueva pregunta";
                pnlOpciones.Visible = false;    // primero se guarda la pregunta, después sus opciones
                return;
            }

            cls_pregunta pregunta = PreguntaLogica.Obtener(IdPregunta);
            if (pregunta == null)
            {
                Response.Redirect("~/CapaPresentacion/Admin/Preguntas.aspx");
                return;
            }

            litTitulo.Text = "Editar pregunta";
            ddlMateria.SelectedValue = pregunta.IdMateria.ToString();
            txtDescripcion.Text = pregunta.Descripcion;
            if (Request.QueryString["nueva"] == "1")
                MostrarMensaje(lblMensaje, "Pregunta creada. Ahora agréguele las opciones.", false);
            CargarOpciones();
        }

        private void CargarOpciones()
        {
            gvOpciones.DataSource = PreguntaLogica.ListarOpciones(IdPregunta);
            gvOpciones.DataBind();

            // Recuerda al administrador si a la pregunta le falta algo.
            cls_pregunta pregunta = PreguntaLogica.Obtener(IdPregunta);
            lblEstado.Text = pregunta.EstaCompleta
                ? "Lista para usarse en exámenes."
                : "Incompleta: " + pregunta.Estado.ToLower() + ". No saldrá en los exámenes hasta corregirlo.";
            lblEstado.CssClass = pregunta.EstaCompleta ? "aviso aviso-exito" : "aviso aviso-alerta";
        }

        private void LimpiarOpcion()
        {
            hfIdOpcion.Value = "0";
            txtOpcion.Text = "";
            chkCorrecta.Checked = false;
            btnGuardarOpcion.Text = "Agregar opción";
        }

        protected void btnGuardarPregunta_Click(object sender, EventArgs e)
        {
            cls_pregunta pregunta = new cls_pregunta();
            pregunta.IdPregunta = IdPregunta;
            pregunta.IdMateria = int.Parse(ddlMateria.SelectedValue);
            pregunta.Descripcion = txtDescripcion.Text;

            bool esNueva = pregunta.IdPregunta == 0;
            string error = PreguntaLogica.Guardar(pregunta);
            if (error != "")
            {
                MostrarMensaje(lblMensaje, error, true);
                return;
            }

            if (esNueva)
            {
                // Se recarga con el id nuevo para poder agregarle opciones.
                Response.Redirect("~/CapaPresentacion/Admin/PreguntaEditar.aspx?id=" + pregunta.IdPregunta + "&nueva=1");
                return;
            }
            MostrarMensaje(lblMensaje, "Pregunta guardada.", false);
        }

        protected void btnGuardarOpcion_Click(object sender, EventArgs e)
        {
            cls_respuesta opcion = new cls_respuesta();
            opcion.IdRespuesta = int.Parse(hfIdOpcion.Value);
            opcion.IdPregunta = IdPregunta;
            opcion.Descripcion = txtOpcion.Text;
            opcion.Correcta = chkCorrecta.Checked;

            string error = PreguntaLogica.GuardarOpcion(opcion);
            if (error != "")
            {
                MostrarMensaje(lblMensaje, error, true);
                return;
            }
            MostrarMensaje(lblMensaje, "Opción guardada.", false);
            LimpiarOpcion();
            CargarOpciones();
        }

        protected void btnCancelarOpcion_Click(object sender, EventArgs e)
        {
            LimpiarOpcion();
        }

        protected void gvOpciones_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int id = int.Parse(e.CommandArgument.ToString());

            if (e.CommandName == "Editar")
            {
                foreach (cls_respuesta opcion in PreguntaLogica.ListarOpciones(IdPregunta))
                {
                    if (opcion.IdRespuesta == id)
                    {
                        hfIdOpcion.Value = opcion.IdRespuesta.ToString();
                        txtOpcion.Text = opcion.Descripcion;
                        chkCorrecta.Checked = opcion.Correcta;
                        btnGuardarOpcion.Text = "Guardar opción";
                    }
                }
            }
            else if (e.CommandName == "Eliminar")
            {
                string error = PreguntaLogica.EliminarOpcion(id);
                if (error != "") MostrarMensaje(lblMensaje, error, true);
                else MostrarMensaje(lblMensaje, "Opción eliminada.", false);
                LimpiarOpcion();
                CargarOpciones();
            }
        }
    }
}
