using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace ExamenUH.CapaDatos
{
    public class cls_pregunta
    {
        public int id { get; set; }
        public string descripcion { get; set; }

        public static int indicePregunta { get; set; } = 0;

    }
}