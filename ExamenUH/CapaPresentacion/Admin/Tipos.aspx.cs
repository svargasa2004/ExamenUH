using System;
using System.Web.UI.WebControls;
using ExamenUH.CapaLogica;
using ExamenUH.Entidades;

namespace ExamenUH.CapaPresentacion.Admin
{
    public partial class Tipos : PaginaAdmin
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) CargarTabla();
        }

        private void CargarTabla()
        {
            gvDatos.DataSource = TipoLogica.Listar();
            gvDatos.DataBind();
        }

        private void Limpiar()
        {
            hfId.Value = "0";
            txtDescripcion.Text = "";
        }

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            cls_tipo tipo = new cls_tipo();
            tipo.IdTipo = int.Parse(hfId.Value);
            tipo.Descripcion = txtDescripcion.Text;

            string error = TipoLogica.Guardar(tipo);
            if (error != "")
            {
                MostrarMensaje(lblMensaje, error, true);
                return;
            }
            MostrarMensaje(lblMensaje, "Tipo guardado.", false);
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
                foreach (cls_tipo tipo in TipoLogica.Listar())
                {
                    if (tipo.IdTipo == id)
                    {
                        hfId.Value = tipo.IdTipo.ToString();
                        txtDescripcion.Text = tipo.Descripcion;
                    }
                }
            }
            else if (e.CommandName == "Eliminar")
            {
                string error = TipoLogica.Eliminar(id);
                if (error != "") MostrarMensaje(lblMensaje, error, true);
                else MostrarMensaje(lblMensaje, "Tipo eliminado.", false);
                Limpiar();
                CargarTabla();
            }
        }
    }
}
