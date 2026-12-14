using System;
using System.Web.UI.WebControls;
using ExamenUH.CapaLogica;
using ExamenUH.Entidades;

namespace ExamenUH.CapaPresentacion.Admin
{
    // Mismo patrón en todos los CRUD: formulario arriba (crear o editar)
    // y tabla abajo con Editar / Eliminar. hfId = 0 significa "nuevo".
    public partial class Roles : PaginaAdmin
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) CargarTabla();
        }

        private void CargarTabla()
        {
            gvDatos.DataSource = RolLogica.Listar();
            gvDatos.DataBind();
        }

        private void Limpiar()
        {
            hfId.Value = "0";
            txtNombre.Text = "";
        }

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            cls_rol rol = new cls_rol();
            rol.IdRol = int.Parse(hfId.Value);
            rol.Nombre = txtNombre.Text;

            string error = RolLogica.Guardar(rol);
            if (error != "")
            {
                MostrarMensaje(lblMensaje, error, true);
                return;
            }
            MostrarMensaje(lblMensaje, "Rol guardado.", false);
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
                foreach (cls_rol rol in RolLogica.Listar())
                {
                    if (rol.IdRol == id)
                    {
                        hfId.Value = rol.IdRol.ToString();
                        txtNombre.Text = rol.Nombre;
                    }
                }
            }
            else if (e.CommandName == "Eliminar")
            {
                string error = RolLogica.Eliminar(id);
                if (error != "") MostrarMensaje(lblMensaje, error, true);
                else MostrarMensaje(lblMensaje, "Rol eliminado.", false);
                Limpiar();
                CargarTabla();
            }
        }
    }
}
