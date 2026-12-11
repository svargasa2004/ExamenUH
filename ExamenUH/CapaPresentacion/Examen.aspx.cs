using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using ExamenUH.CapaDatos;
using ExamenUH.CapaLogica;

namespace ExamenUH.CapaPresentacion
{
    public partial class Examen : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                MostrarPreguntas();
            }

        }

        public void MostrarPreguntas()
        {
            List<ExamenUH.CapaDatos.cls_pregunta> preguntas = ExamenUH.CapaLogica.Examen_logica.ObtenerPreguntas();
            lblPregunta.Text = preguntas[0].descripcion;

            List<ExamenUH.CapaDatos.cls_respuesta> respuestas = ExamenUH.CapaLogica.Examen_logica.ObtenerRespuestas(preguntas[0].id);
            if (respuestas.Count <= 2)
            {
                RadioButton1.Text = respuestas[0].descripcion;
                RadioButton2.Text = respuestas[1].descripcion;
                RadioButton3.Visible = false;
                RadioButton4.Visible = false;
            }
            else
            {
                RadioButton1.Visible = true;
                RadioButton2.Visible = true;
                RadioButton3.Visible = true;
                RadioButton4.Visible = true;
                RadioButton1.Text = respuestas[0].descripcion;
                RadioButton2.Text = respuestas[1].descripcion;
                RadioButton3.Text = respuestas[2].descripcion;
                RadioButton4.Text = respuestas[3].descripcion;
            }

        }

        protected void btnSiguiente_Click(object sender, EventArgs e)
        {
            int codigo = Examen_logica.Listapreguntas[cls_pregunta.indicePregunta].id;
            List<ExamenUH.CapaDatos.cls_respuesta> res = ExamenUH.CapaLogica.Examen_logica.ObtenerRespuestas(codigo);
            int codigorespuesta = 0;


            if (res.Count > 2)
            {

                if (RadioButton1.Checked)
                {

                    if (res[0].corecta == true)
                    {
                        cls_respuesta.puntobtenidos += 1;
                    }
                }
                else if (RadioButton2.Checked)
                {
                    if (res[1].corecta == true)
                    {
                        cls_respuesta.puntobtenidos += 1;
                    }
                }
                else if (RadioButton3.Checked)
                {
                    if (res[2].corecta == true)
                    {
                        cls_respuesta.puntobtenidos += 1;
                    }
                }
                else if (RadioButton4.Checked)
                {
                    if (res[3].corecta == true)
                    {
                        cls_respuesta.puntobtenidos += 1;
                    }
                }
            }
            else
            {
                if (RadioButton1.Checked)
                {
                    if (res[0].corecta == true)
                    {
                        cls_respuesta.puntobtenidos += 1;
                    }
                }
                else if (RadioButton2.Checked)
                {
                    if (res[1].corecta == true)
                    {
                        cls_respuesta.puntobtenidos += 1;
                    }
                }


                if (cls_pregunta.indicePregunta == Examen_logica.Listapreguntas.Count - 1)
                {
                    btnSiguiente.Text = "Finalizar";
                }

            } 

                cls_pregunta.indicePregunta++;

                if (cls_pregunta.indicePregunta >= Examen_logica.Listapreguntas.Count)
                {
                    Response.Redirect("Notafinal.aspx");
                }
                
               


                lblPregunta.Text = Examen_logica.Listapreguntas[cls_pregunta.indicePregunta].descripcion;
                 int codigopregunta = Examen_logica.Listapreguntas[cls_pregunta.indicePregunta].id;

                List<ExamenUH.CapaDatos.cls_respuesta> respuestas = ExamenUH.CapaLogica.Examen_logica.ObtenerRespuestas(codigopregunta);
                {
                    if (respuestas.Count <= 2)
                    {
                        RadioButton1.Text = respuestas[0].descripcion;
                        RadioButton2.Text = respuestas[1].descripcion;
                        RadioButton3.Visible = false;
                        RadioButton4.Visible = false;
                    }
                    else
                    {
                        RadioButton1.Visible = true;
                        RadioButton2.Visible = true;
                        RadioButton3.Visible = true;
                        RadioButton4.Visible = true;
                        RadioButton1.Text = respuestas[0].descripcion;
                        RadioButton2.Text = respuestas[1].descripcion;
                        RadioButton3.Text = respuestas[2].descripcion;
                        RadioButton4.Text = respuestas[3].descripcion;

                    }

                }
            }

        

        protected void btnanterior_Click(object sender, EventArgs e)
        {
            if (cls_pregunta.indicePregunta > 0)
            {
                cls_pregunta.indicePregunta--;
                lblPregunta.Text = Examen_logica.Listapreguntas[cls_pregunta.indicePregunta].descripcion;
                int codigopregunta = Examen_logica.Listapreguntas[cls_pregunta.indicePregunta].id;
                List<ExamenUH.CapaDatos.cls_respuesta> respuestas = ExamenUH.CapaLogica.Examen_logica.ObtenerRespuestas(codigopregunta);
                {
                    if (respuestas.Count <= 2)
                    {
                        RadioButton1.Text = respuestas[0].descripcion;
                        RadioButton2.Text = respuestas[1].descripcion;
                        RadioButton3.Visible = false;
                        RadioButton4.Visible = false;
                    }
                    else
                    {
                        RadioButton1.Visible = true;
                        RadioButton2.Visible = true;
                        RadioButton3.Visible = true;
                        RadioButton4.Visible = true;
                        RadioButton1.Text = respuestas[0].descripcion;
                        RadioButton2.Text = respuestas[1].descripcion;
                        RadioButton3.Text = respuestas[2].descripcion;
                        RadioButton4.Text = respuestas[3].descripcion;
                    }
                }
            }
        }
    }
}