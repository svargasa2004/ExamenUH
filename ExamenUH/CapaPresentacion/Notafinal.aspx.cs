using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using ExamenUH.CapaDatos;

namespace ExamenUH.CapaPresentacion
{
    public partial class Notafinal : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            lblNotaFinal.Text = cls_respuesta.puntobtenidos.ToString();
        }
    }
}