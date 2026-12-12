using System;
using System.Data;

namespace ExamenUH.CapaDatos
{
    // Ayuda a leer columnas que pueden venir vacías (NULL) desde la base.
    internal static class Leer
    {
        public static int? EnteroNulo(DataRow fila, string columna)
        {
            if (fila[columna] == DBNull.Value) return null;
            return Convert.ToInt32(fila[columna]);
        }

        public static decimal? DecimalNulo(DataRow fila, string columna)
        {
            if (fila[columna] == DBNull.Value) return null;
            return Convert.ToDecimal(fila[columna]);
        }

        public static bool? BoolNulo(DataRow fila, string columna)
        {
            if (fila[columna] == DBNull.Value) return null;
            return Convert.ToBoolean(fila[columna]);
        }

        public static DateTime? FechaNula(DataRow fila, string columna)
        {
            if (fila[columna] == DBNull.Value) return null;
            return Convert.ToDateTime(fila[columna]);
        }
    }
}
