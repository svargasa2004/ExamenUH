using System;

namespace ExamenUH.CapaPresentacion
{
    // Hereda de PaginaBase: hace falta sesión, pero cualquier rol la puede ver.
    public partial class SinAcceso : PaginaBase
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }
    }
}
