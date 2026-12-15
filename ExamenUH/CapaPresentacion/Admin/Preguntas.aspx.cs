using System;
using System.Web.UI.WebControls;
using ExamenUH.CapaLogica;

namespace ExamenUH.CapaPresentacion.Admin
{
    // Lista de preguntas. Crear y editar se hace en PreguntaEditar.aspx,
    // donde se ven la pregunta y sus opciones juntas.
    public partial class Preguntas : PaginaAdmin
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LlenarLista(ddlMateria, MateriaLogica.Listar(), "Nombre", "IdMateria", "Todas");
                CargarTabla();
            }
        }

        private void CargarTabla()
        {
            gvDatos.DataSource = PreguntaLogica.Listar(int.Parse(ddlMateria.SelectedValue));
            gvDatos.DataBind();
        }

        protected void ddlMateria_SelectedIndexChanged(object sender, EventArgs e)
        {
            CargarTabla();
        }

        protected void gvDatos_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Eliminar") return;

            string error = PreguntaLogica.Eliminar(int.Parse(e.CommandArgument.ToString()));
            if (error != "") MostrarMensaje(lblMensaje, error, true);
            else MostrarMensaje(lblMensaje, "Pregunta eliminada.", false);
            CargarTabla();
        }
    }
}
