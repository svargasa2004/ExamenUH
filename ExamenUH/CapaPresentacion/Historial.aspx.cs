using System;
using ExamenUH.CapaLogica;

namespace ExamenUH.CapaPresentacion
{
    // Alumno: ve solo sus intentos. Profesor y administrador: ven los de todos.
    // Esa regla está en ExamenLogica.Historial, no aquí.
    public partial class Historial : PaginaBase
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            bool veTodo = ExamenLogica.PuedeVerTodo(UsuarioActual);
            litTitulo.Text = veTodo ? "Historial de exámenes" : "Mis notas";
            gvIntentos.Columns[1].Visible = veTodo;   // columna "Estudiante"

            gvIntentos.DataSource = ExamenLogica.Historial(UsuarioActual);
            gvIntentos.DataBind();
        }
    }
}
