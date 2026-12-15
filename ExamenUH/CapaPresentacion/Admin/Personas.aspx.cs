using System;
using System.Web.UI.WebControls;
using ExamenUH.CapaLogica;
using ExamenUH.Entidades;

namespace ExamenUH.CapaPresentacion.Admin
{
    public partial class Personas : PaginaAdmin
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LlenarLista(ddlTipo, TipoLogica.Listar(), "Descripcion", "IdTipo", "Seleccione...");
                CargarTabla();
            }
        }

        private void CargarTabla()
        {
            gvDatos.DataSource = PersonaLogica.Listar();
            gvDatos.DataBind();
        }

        private void Limpiar()
        {
            hfId.Value = "0";
            ddlTipo.SelectedValue = "0";
            txtIdentificacion.Text = "";
            txtNombre.Text = "";
            txtApellidos.Text = "";
        }

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            cls_persona persona = new cls_persona();
            persona.IdPersona = int.Parse(hfId.Value);
            persona.IdTipo = int.Parse(ddlTipo.SelectedValue);
            persona.Identificacion = txtIdentificacion.Text;
            persona.Nombre = txtNombre.Text;
            persona.Apellidos = txtApellidos.Text;

            string error = PersonaLogica.Guardar(persona);
            if (error != "")
            {
                MostrarMensaje(lblMensaje, error, true);
                return;
            }
            MostrarMensaje(lblMensaje, "Persona guardada.", false);
            Limpiar();
            CargarTabla();
        }

        protected void btnCancelar_Click(object sender, EventArgs e)
        {
            Limpiar();
        }

        protected void gvDatos_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int id = int.Parse(e.CommandArgument.ToString());

            if (e.CommandName == "Editar")
            {
                foreach (cls_persona persona in PersonaLogica.Listar())
                {
                    if (persona.IdPersona == id)
                    {
                        hfId.Value = persona.IdPersona.ToString();
                        ddlTipo.SelectedValue = persona.IdTipo.ToString();
                        txtIdentificacion.Text = persona.Identificacion;
                        txtNombre.Text = persona.Nombre;
                        txtApellidos.Text = persona.Apellidos;
                    }
                }
            }
            else if (e.CommandName == "Eliminar")
            {
                string error = PersonaLogica.Eliminar(id);
                if (error != "") MostrarMensaje(lblMensaje, error, true);
                else MostrarMensaje(lblMensaje, "Persona eliminada.", false);
                Limpiar();
                CargarTabla();
            }
        }
    }
}
