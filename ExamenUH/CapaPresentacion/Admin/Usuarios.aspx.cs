using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using ExamenUH.CapaLogica;
using ExamenUH.Entidades;

namespace ExamenUH.CapaPresentacion.Admin
{
    public partial class Usuarios : PaginaAdmin
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LlenarListas();
                CargarTabla();
            }
        }

        private void LlenarListas()
        {
            // En la lista de personas se muestra "Apellidos, Nombre (identificación)".
            ddlPersona.Items.Clear();
            ddlPersona.Items.Add(new ListItem("Seleccione...", "0"));
            foreach (cls_persona persona in PersonaLogica.Listar())
            {
                string texto = persona.Apellidos + ", " + persona.Nombre + " (" + persona.Identificacion + ")";
                ddlPersona.Items.Add(new ListItem(texto, persona.IdPersona.ToString()));
            }

            LlenarLista(ddlRol, RolLogica.Listar(), "Nombre", "IdRol", "Seleccione...");
        }

        private void CargarTabla()
        {
            gvDatos.DataSource = UsuarioLogica.Listar();
            gvDatos.DataBind();
        }

        private void Limpiar()
        {
            hfId.Value = "0";
            ddlPersona.SelectedValue = "0";
            ddlRol.SelectedValue = "0";
            txtCorreo.Text = "";
            chkActivo.Checked = true;
            lblAyudaClave.Text = "Mínimo 8 caracteres.";
        }

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            cls_usuario usuario = new cls_usuario();
            usuario.IdUsuario = int.Parse(hfId.Value);
            usuario.IdPersona = int.Parse(ddlPersona.SelectedValue);
            usuario.IdRol = int.Parse(ddlRol.SelectedValue);
            usuario.Correo = txtCorreo.Text;
            usuario.Activo = chkActivo.Checked;

            string error = UsuarioLogica.Guardar(usuario, txtClave.Text, UsuarioActual.IdUsuario);
            if (error != "")
            {
                MostrarMensaje(lblMensaje, error, true);
                return;
            }
            MostrarMensaje(lblMensaje, "Usuario guardado.", false);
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
                List<cls_usuario> usuarios = UsuarioLogica.Listar();
                foreach (cls_usuario usuario in usuarios)
                {
                    if (usuario.IdUsuario == id)
                    {
                        hfId.Value = usuario.IdUsuario.ToString();
                        ddlPersona.SelectedValue = usuario.IdPersona.ToString();
                        ddlRol.SelectedValue = usuario.IdRol.ToString();
                        txtCorreo.Text = usuario.Correo;
                        chkActivo.Checked = usuario.Activo;
                        lblAyudaClave.Text = "Déjela vacía para mantener la clave actual.";
                    }
                }
            }
            else if (e.CommandName == "Eliminar")
            {
                string error = UsuarioLogica.Eliminar(id, UsuarioActual.IdUsuario);
                if (error != "") MostrarMensaje(lblMensaje, error, true);
                else MostrarMensaje(lblMensaje, "Usuario eliminado.", false);
                Limpiar();
                CargarTabla();
            }
        }
    }
}
