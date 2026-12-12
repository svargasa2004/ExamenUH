using System;
using System.Collections.Generic;
using ExamenUH.CapaDatos;
using ExamenUH.Entidades;

namespace ExamenUH.CapaLogica
{
    public static class MateriaLogica
    {
        public static List<cls_materia> Listar()
        {
            return MateriaDatos.Listar();
        }
    }
}
