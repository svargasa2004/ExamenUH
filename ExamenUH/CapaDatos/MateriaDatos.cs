using System;
using System.Collections.Generic;
using System.Data;
using ExamenUH.Entidades;

namespace ExamenUH.CapaDatos
{
    public static class MateriaDatos
    {
        public static List<cls_materia> Listar()
        {
            DataTable tabla = DBconn.Consultar("sp_Materia_Listar");
            List<cls_materia> lista = new List<cls_materia>();
            foreach (DataRow fila in tabla.Rows)
            {
                cls_materia materia = new cls_materia();
                materia.IdMateria = Convert.ToInt32(fila["IdMateria"]);
                materia.Nombre = fila["Nombre"].ToString();
                materia.CantidadPreguntas = Convert.ToInt32(fila["CantidadPreguntas"]);
                lista.Add(materia);
            }
            return lista;
        }
    }
}
