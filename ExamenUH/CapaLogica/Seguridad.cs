using System;
using System.Security.Cryptography;
using System.Text;

namespace ExamenUH.CapaLogica
{
    // Manejo de claves. La clave nunca se guarda: se guarda el hash de (sal + clave).
    // La sal es un texto al azar distinto para cada usuario, así dos personas
    // con la misma clave tienen hashes diferentes.
    public static class Seguridad
    {
        public static string GenerarSal()
        {
            return Guid.NewGuid().ToString("N");   // 32 caracteres al azar
        }

        // Encoding.Unicode = el mismo formato que NVARCHAR en SQL Server, por eso
        // el hash coincide con el que calcula HASHBYTES en el script.
        public static byte[] CalcularHash(string sal, string clave)
        {
            using (SHA256 sha = SHA256.Create())
            {
                return sha.ComputeHash(Encoding.Unicode.GetBytes(sal + clave));
            }
        }

        public static bool HashesIguales(byte[] a, byte[] b)
        {
            if (a == null || b == null || a.Length != b.Length) return false;
            for (int i = 0; i < a.Length; i++)
            {
                if (a[i] != b[i]) return false;
            }
            return true;
        }
    }
}
