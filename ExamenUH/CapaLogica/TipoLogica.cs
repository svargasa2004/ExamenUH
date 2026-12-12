using System;
using System.Collections.Generic;
using ExamenUH.CapaDatos;
using ExamenUH.Entidades;

namespace ExamenUH.CapaLogica
{
    public static class TipoLogica
    {
        public static List<cls_tipo> Listar()
        {
            return TipoDatos.Listar();
        }

        public static string Guardar(cls_tipo tipo)
        {
            string error = Validar.Texto(tipo.Descripcion, "Descripción", 50);
            if (error != "") return error;

            tipo.Descripcion = tipo.Descripcion.Trim();
            try
            {
                if (tipo.IdTipo == 0) TipoDatos.Insertar(tipo);
                else TipoDatos.Actualizar(tipo);
                return "";
            }
            catch (ExcepcionDatos ex)
            {
                return ex.Message;
            }
        }

        public static string Eliminar(int idTipo)
        {
            try
            {
                TipoDatos.Eliminar(idTipo);
                return "";
            }
            catch (ExcepcionDatos ex)
            {
                return ex.Message;
            }
        }
    }
}
