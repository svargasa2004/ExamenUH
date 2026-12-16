using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using ExamenUH.CapaLogica;
using ExamenUH.Entidades;

namespace ExamenUH.CapaPresentacion
{
    public partial class Inicio : PaginaBase
    {
        private const int CantidadRecientes = 5;

        // La página la usa para el texto "Necesita 70 para aprobar".
        protected decimal NotaMinima
        {
            get { return ExamenLogica.NotaMinima; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            bool esAlumno = UsuarioActual.IdRol == RolesSistema.Alumno;
            pnlAlumno.Visible = esAlumno;
            pnlPersonal.Visible = !esAlumno;
            lnkPreguntas.Visible = UsuarioActual.IdRol == RolesSistema.Administrador;

            if (IsPostBack) return;

            // Solo el primer nombre en el saludo.
            string nombre = UsuarioActual.NombreCompleto.Split(' ')[0];
            litSaludo.Text = Server.HtmlEncode("Hola, " + nombre);

            if (esAlumno)
            {
                lblIndicacion.Text = "Elija una materia para empezar. Puede volver a cualquier pregunta antes de terminar.";
                litRecientes.Text = "Sus últimos resultados";
                rptMaterias.DataSource = MateriaLogica.Listar();
                rptMaterias.DataBind();
            }
            else
            {
                lblIndicacion.Text = "Desde aquí puede revisar cómo les va a los estudiantes.";
                litRecientes.Text = "Exámenes más recientes";
            }

            // Se muestran solo los más recientes; la lista completa está en Historial.
            List<cls_intento> intentos = ExamenLogica.Historial(UsuarioActual);
            if (intentos.Count > CantidadRecientes)
                intentos = intentos.GetRange(0, CantidadRecientes);

            rptRecientes.DataSource = intentos;
            rptRecientes.DataBind();
            pnlSinRecientes.Visible = intentos.Count == 0;
        }

        // Alumno: solo la fecha. Profesor y administrador: también el nombre del estudiante.
        protected string DetalleReciente(cls_intento intento)
        {
            string fecha = intento.FechaInicio.ToString("dd/MM/yyyy HH:mm");
            if (UsuarioActual.IdRol == RolesSistema.Alumno) return fecha;
            return intento.Estudiante + ", " + fecha;
        }

        protected void rptMaterias_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName != "Empezar") return;

            int idMateria = int.Parse(e.CommandArgument.ToString());
            int idIntento;
            string error = ExamenLogica.Iniciar(UsuarioActual.IdUsuario, idMateria, out idIntento);
            if (error != "")
            {
                MostrarMensaje(lblMensaje, error, true);
                return;
            }

            // Solo se guarda el id del intento; las respuestas quedan en la base.
            Session["idIntento"] = idIntento;
            Response.Redirect("~/CapaPresentacion/Examen.aspx");
        }
    }
}
