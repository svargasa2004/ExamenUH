<%@ Page Title="Resultado" Language="C#" MasterPageFile="~/CapaPresentacion/Site.Master" AutoEventWireup="true" CodeBehind="Notafinal.aspx.cs" Inherits="ExamenUH.CapaPresentacion.Notafinal" %>

<asp:Content ID="Content1" ContentPlaceHolderID="Contenido" runat="server">
    <%-- pnlPagina recibe el color de la materia (tema-1, tema-2 o tema-3). --%>
    <asp:Panel ID="pnlPagina" runat="server" CssClass="examen">
        <asp:Label ID="lblMensaje" runat="server" EnableViewState="false"></asp:Label>

        <asp:Panel ID="pnlResultado" runat="server">
            <div class="resultado-cabecera">
                <%-- El anillo se llena según la nota (la variable --nota la pone el código). --%>
                <div id="anillo" runat="server" class="anillo">
                    <div class="anillo-centro">
                        <div>
                            <strong><asp:Literal ID="litNota" runat="server"></asp:Literal></strong>
                            <small>de 100</small>
                        </div>
                    </div>
                </div>

                <div class="resultado-texto">
                    <asp:Label ID="lblEstado" runat="server"></asp:Label>
                    <h1><asp:Literal ID="litMateria" runat="server"></asp:Literal></h1>
                    <asp:Label ID="lblEstudiante" runat="server" CssClass="subtitulo"></asp:Label>
                    <div class="cifras">
                        <div><strong><asp:Literal ID="litCorrectas" runat="server"></asp:Literal></strong><small>correctas</small></div>
                        <div><strong><asp:Literal ID="litIncorrectas" runat="server"></asp:Literal></strong><small>incorrectas</small></div>
                        <div><strong><asp:Literal ID="litTotal" runat="server"></asp:Literal></strong><small>preguntas</small></div>
                    </div>
                </div>
            </div>

            <h2>Revisión pregunta por pregunta</h2>
            <%-- Server.HtmlEncode evita que un "<" dentro de una pregunta rompa la página. --%>
            <asp:Repeater ID="rptDetalle" runat="server">
                <ItemTemplate>
                    <div class='item <%# (bool)Eval("EsCorrecta") ? "bien" : "mal" %>'>
                        <span class="item-icono" aria-hidden="true"><%# (bool)Eval("EsCorrecta") ? "&#10003;" : "&#10007;" %></span>
                        <div class="item-pregunta"><%# Eval("Orden") %>. <%# Server.HtmlEncode(Convert.ToString(Eval("Pregunta"))) %></div>
                        <div class="item-respuesta">Respondió: <%# Server.HtmlEncode(Convert.ToString(Eval("RespuestaElegida"))) %></div>
                        <asp:PlaceHolder runat="server" Visible='<%# !(bool)Eval("EsCorrecta") %>'>
                            <div class="item-correcta">Correcta: <%# Server.HtmlEncode(Convert.ToString(Eval("RespuestaCorrecta"))) %></div>
                        </asp:PlaceHolder>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </asp:Panel>

        <div class="acciones acciones-centro">
            <asp:HyperLink ID="lnkOtro" runat="server" NavigateUrl="~/CapaPresentacion/Inicio.aspx" CssClass="btn btn-principal">Hacer otro examen</asp:HyperLink>
            <asp:HyperLink ID="lnkHistorial" runat="server" NavigateUrl="~/CapaPresentacion/Historial.aspx" CssClass="btn btn-secundario">Ver historial</asp:HyperLink>
        </div>
    </asp:Panel>
</asp:Content>
