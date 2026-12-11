using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace ExamenUH.CapaDatos
{
    public class cls_respuesta
    {
        public int id { get; set; }
        public string descripcion { get; set; }

        public bool corecta { get; set; }
        public int idpregunta { get; set; }

        public static float puntobtenidos { get; set; } = 0;
    }
}