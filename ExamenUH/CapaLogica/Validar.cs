using System;
using System.Text.RegularExpressions;

namespace ExamenUH.CapaLogica
{
    // Validaciones que se repiten en varios CRUD.
    internal static class Validar
    {
        // Devuelve un mensaje si el campo está vacío o es muy largo; "" si está bien.
        public static string Texto(string valor, string campo, int maximo)
        {
            if (string.IsNullOrWhiteSpace(valor))
                return "El campo " + campo + " es obligatorio.";
            if (valor.Trim().Length > maximo)
                return "El campo " + campo + " admite máximo " + maximo + " caracteres.";
            return "";
        }

        // Forma básica de un correo: algo@algo.algo
        public static bool Correo(string correo)
        {
            return Regex.IsMatch(correo ?? "", @"^[^@\s]+@[^@\s]+\.[^@\s]+$");
        }
    }
}
